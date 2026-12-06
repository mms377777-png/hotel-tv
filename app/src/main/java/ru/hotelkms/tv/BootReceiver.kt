package ru.hotelkms.tv

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** После включения ТВ запускает процесс приложения, а с ним — автопроверку интернета. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        AdbKeeper.ensure(context)
        AutoChecker.start(context)
        NetGuard.start(context)
        TunerGuardService.start(context)
    }
}
