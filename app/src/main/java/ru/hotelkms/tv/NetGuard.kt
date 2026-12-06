package ru.hotelkms.tv

import android.content.Context
import android.net.wifi.WifiManager
import android.util.Log
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * 06.12.2026 (Сити 14: ТВ потерял сеть, adb закрыт, удалённо не достать): ТВ сам лечит потерю интернета, без стойки и adb.
 * Каждые 2 минуты лёгкая проверка. Нет интернета 10 минут подряд — переподключение Wi-Fi (reassociate/reconnect) и
 * перезапуск отладки по Wi-Fi; 25 минут — выключить/включить Wi-Fi. Не больше 3 раз в сутки каждая ступень,
 * гостя это не задевает (ТВ и так без интернета). Перезагрузку приложение само сделать не может (нет права REBOOT) —
 * ночную перезагрузку делает стойка по adb. Результат каждой ступени (что вернула система) пишется в журнал:
 * на целевой версии 29+ системные вызовы Wi-Fi могут отказывать — так узнаем, что реально работает на этой прошивке.
 * Проверка вручную: файл files/ng_test (кладёт стойка через run-as) — выполнить обе ступени сразу.
 */
object NetGuard {
    private const val TAG = "HotelTV"
    private const val PERIOD_MS = 2L * 60 * 1000
    private const val STEP1_MIN = 10
    private const val STEP2_MIN = 25
    private const val MAX_PER_DAY = 3

    @Volatile private var started = false
    private lateinit var appCtx: Context
    private var downSince = 0L
    private var stage = 0
    private var day = ""
    private var s1 = 0
    private var s2 = 0

    private val loop = object : Runnable {
        override fun run() {
            Bg.io.execute { try { tick() } catch (t: Throwable) { Log.w(TAG, "NetGuard: $t") } }
            Bg.main.postDelayed(this, PERIOD_MS)
        }
    }

    fun start(ctx: Context) {
        if (started) return
        started = true
        appCtx = ctx.applicationContext
        Bg.main.postDelayed(loop, 90_000)
    }

    private fun online(): Boolean {
        val urls = listOf(Prefs(appCtx).pingUrl, "http://connectivitycheck.gstatic.com/generate_204")
        for (u in urls) {
            try {
                val c = Http.open(u, 5000, 5000)
                try { if (c.responseCode in 200..399) return true } finally { c.disconnect() }
            } catch (t: Throwable) { }
        }
        return false
    }

    private fun today(): String = SimpleDateFormat("yyyyMMdd", Locale.US).format(Date())

    private fun tick() {
        val ctx = appCtx
        val test = File(ctx.filesDir, "ng_test")
        if (test.exists()) {
            test.delete()
            step1(true)
            Thread.sleep(15_000)
            step2(true)
            return
        }
        if (online()) {
            if (downSince > 0L && stage > 0) {
                val m = (System.currentTimeMillis() - downSince) / 60000
                Journal.send(ctx, "netguard", "set vernulas cherez $m min, stupen $stage")
            }
            downSince = 0L; stage = 0
            return
        }
        val now = System.currentTimeMillis()
        if (downSince == 0L) downSince = now
        val mins = (now - downSince) / 60000
        val t = today()
        if (t != day) { day = t; s1 = 0; s2 = 0 }
        if (stage < 1 && mins >= STEP1_MIN && s1 < MAX_PER_DAY) { stage = 1; s1++; step1(false) }
        else if (stage < 2 && mins >= STEP2_MIN && s2 < MAX_PER_DAY) { stage = 2; s2++; step2(false) }
    }

    @Suppress("DEPRECATION")
    private fun step1(manual: Boolean) {
        val ctx = appCtx
        val wm = ctx.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
        val r1 = try { wm?.reassociate() } catch (t: Throwable) { null }
        val r2 = try { wm?.reconnect() } catch (t: Throwable) { null }
        AdbKeeper.restartWifiDebug(ctx)
        Journal.send(ctx, "netguard", "stupen1 ${if (manual) "test" else "set net"} reassociate=$r1 reconnect=$r2 adb-perezapusk")
    }

    @Suppress("DEPRECATION")
    private fun step2(manual: Boolean) {
        val ctx = appCtx
        val wm = ctx.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
        val off = try { wm?.setWifiEnabled(false) } catch (t: Throwable) { null }
        Thread.sleep(6_000)
        val on = try { wm?.setWifiEnabled(true) } catch (t: Throwable) { null }
        Journal.send(ctx, "netguard", "stupen2 ${if (manual) "test" else "set net"} wifi-off=$off wifi-on=$on")
    }
}
