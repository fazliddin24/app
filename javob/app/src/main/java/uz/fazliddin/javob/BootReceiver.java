package uz.fazliddin.javob;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

public class BootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        if (intent == null || !Intent.ACTION_BOOT_COMPLETED.equals(intent.getAction())) {
            return;
        }
        if (!History.enabled(context)) {
            return;
        }
        try {
            context.startForegroundService(new Intent(context, Auto.class));
        } catch (RuntimeException ignored) {
            Auto.note = "Telefon yoqildi. Ilovadan qayta yoqing.";
        }
    }
}
