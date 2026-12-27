package uz.fazliddin.javob;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.database.Cursor;
import android.graphics.drawable.Icon;
import android.media.MediaPlayer;
import android.net.Uri;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.os.PowerManager;
import android.provider.CallLog;
import android.provider.ContactsContract;
import android.telecom.TelecomManager;
import android.telephony.TelephonyManager;

public class Auto extends Service {
    static final String STOP = "uz.fazliddin.javob.STOP";
    static String note = "Avtomatik javob o‘chiq";
    static boolean running;

    MediaPlayer audio;
    NotificationManager nm;
    TelecomManager phone;
    boolean registered;
    long stamp;
    String incomingNumber = "";
    TelephonyManager tm;
    PowerManager.WakeLock wake;
    final Handler h = new Handler(Looper.getMainLooper());
    final Flow flow = new Flow();
    final Runnable answer = this::answerNow;
    final Runnable sound = this::startSound;
    final Runnable safety = () -> finish("Ijro vaqti tugadi");
    final Runnable timeout = () -> {
        if (flow.phase == Flow.Phase.REQUEST) {
            close("Javob tasdiqlanmadi. Aloqani tekshiring");
        }
    };
    final BroadcastReceiver receiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (!running || intent == null || !TelephonyManager.ACTION_PHONE_STATE_CHANGED.equals(intent.getAction())) {
                return;
            }
            String extraNumber = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER);
            if (extraNumber != null && !extraNumber.isEmpty()) {
                incomingNumber = extraNumber;
            }
            String stateName = intent.getStringExtra(TelephonyManager.EXTRA_STATE);
            int state = TelephonyManager.EXTRA_STATE_IDLE.equals(stateName) ? 0
                    : TelephonyManager.EXTRA_STATE_RINGING.equals(stateName) ? 1
                    : TelephonyManager.EXTRA_STATE_OFFHOOK.equals(stateName) ? 2 : -1;
            switch (flow.update(state)) {
                case TIMER:
                    stamp = System.currentTimeMillis();
                    wake.acquire(32000L);
                    show("5 soniya kutilmoqda");
                    h.postDelayed(answer, Flow.WAIT_MS);
                    break;
                case CANCEL:
                    close(state == 2 ? "Qo‘lda javob berildi" : "Qo‘ng‘iroq bekor qilindi");
                    break;
                case END:
                    close("Yozuv tugashidan oldin uzildi");
                    break;
                case INTERRUPT:
                    close("Boshqa qo‘ng‘iroq keldi. Aloqani tekshiring");
                    break;
                case START:
                    h.removeCallbacks(timeout);
                    h.postDelayed(sound, 600L);
                    break;
                default:
                    if (state == 0) {
                        show("Yoqilgan · qo‘ng‘iroq kutilmoqda");
                    }
                    break;
            }
        }
    };

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public void onCreate() {
        super.onCreate();
        phone = getSystemService(TelecomManager.class);
        tm = getSystemService(TelephonyManager.class);
        nm = getSystemService(NotificationManager.class);
        nm.createNotificationChannel(new NotificationChannel("javob", "Avtomatik javob", NotificationManager.IMPORTANCE_LOW));
        wake = getSystemService(PowerManager.class).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "Javob:call");
        wake.setReferenceCounted(false);
    }

    Notification notification() {
        PendingIntent open = PendingIntent.getActivity(this, 1, new Intent(this, Main.class), PendingIntent.FLAG_IMMUTABLE);
        PendingIntent stop = PendingIntent.getService(this, 2, new Intent(this, Auto.class).setAction(STOP), PendingIntent.FLAG_IMMUTABLE);
        return new Notification.Builder(this, "javob")
                .setSmallIcon(android.R.drawable.sym_call_incoming)
                .setContentTitle("Javob · 5 soniya")
                .setContentText(note)
                .setOnlyAlertOnce(true)
                .setOngoing(true)
                .setContentIntent(open)
                .addAction(new Notification.Action.Builder((Icon) null, "O‘chirish", stop).build())
                .build();
    }

    void show(String text) {
        note = text;
        if (running) {
            nm.notify(7, notification());
        }
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent != null && STOP.equals(intent.getAction())) {
            History.setEnabled(this, false);
            stopSelf();
            return START_NOT_STICKY;
        }
        if (running) {
            return START_STICKY;
        }
        try {
            note = "Yoqilgan · qo‘ng‘iroq kutilmoqda";
            startForeground(7, notification());
        } catch (RuntimeException e) {
            note = "Yoqilmadi. Ruxsatlar va telefon holatini tekshiring";
            stopSelf();
            return START_NOT_STICKY;
        }
        if (has(android.Manifest.permission.READ_PHONE_STATE)
                && has(android.Manifest.permission.ANSWER_PHONE_CALLS)
                && phone != null
                && tm != null
                && !phone.isInCall()
                && tm.getCallState() == TelephonyManager.CALL_STATE_IDLE) {
            registerReceiver(receiver, new IntentFilter(TelephonyManager.ACTION_PHONE_STATE_CHANGED), Context.RECEIVER_NOT_EXPORTED);
            running = true;
            registered = true;
            History.setEnabled(this, true);
            return START_STICKY;
        }
        note = "Yoqilmadi. Ruxsatlar va telefon holatini tekshiring";
        History.setEnabled(this, false);
        stopSelf();
        return START_NOT_STICKY;
    }

    void answerNow() {
        try {
            int callState = tm.getCallState();
            if (flow.request(callState == TelephonyManager.CALL_STATE_RINGING)) {
                phone.acceptRingingCall();
                h.postDelayed(timeout, 6000L);
            } else {
                close("Avtomatik javob bekor qilindi");
                if (callState == TelephonyManager.CALL_STATE_IDLE) {
                    flow.update(0);
                }
            }
        } catch (RuntimeException e) {
            close("Avtomatik javob amalga oshmadi");
        }
    }

    void startSound() {
        if (flow.phase != Flow.Phase.PLAY) {
            return;
        }
        try {
            if (tm.getCallState() != TelephonyManager.CALL_STATE_OFFHOOK) {
                close("Aloqa o‘zgardi");
                return;
            }
            audio = MediaPlayer.create(this, R.raw.fazliddin);
            if (audio == null) {
                throw new IllegalStateException();
            }
            audio.setOnCompletionListener(player -> {
                if (player == audio) {
                    finish("Yozuv telefonda ijro etildi");
                }
            });
            audio.setOnErrorListener((player, what, extra) -> {
                if (player != audio) {
                    return true;
                }
                finish("Ijro xatosi");
                return true;
            });
            audio.start();
            show("Yozuv ijro etilmoqda");
            h.postDelayed(safety, Math.max(16000L, audio.getDuration() + 4000L));
        } catch (RuntimeException e) {
            finish("Ijro xatosi");
        }
    }

    void finish(String text) {
        if (flow.phase != Flow.Phase.PLAY) {
            return;
        }
        try {
            if (tm.getCallState() == TelephonyManager.CALL_STATE_OFFHOOK && !phone.endCall()) {
                text = text + ". Aloqani tekshiring";
            }
        } catch (RuntimeException e) {
            text = text + ". Aloqani o‘zingiz uzing";
        }
        close(text);
    }

    void close(String text) {
        h.removeCallbacks(answer);
        h.removeCallbacks(timeout);
        h.removeCallbacks(sound);
        h.removeCallbacks(safety);
        if (audio != null) {
            audio.release();
            audio = null;
        }
        if (wake != null && wake.isHeld()) {
            wake.release();
        }
        if (flow.phase != Flow.Phase.READY) {
            flow.phase = Flow.Phase.BUSY;
        }
        final long time = stamp;
        final String number = incomingNumber;
        stamp = 0L;
        incomingNumber = "";
        if (time != 0) {
            History.save(this, time, "", number, text);
            h.postDelayed(() -> lookup(time, number), 2500L);
        }
        if (flow.phase == Flow.Phase.READY) {
            text = "Yoqilgan · qo‘ng‘iroq kutilmoqda";
        }
        show(text);
    }

    boolean has(String permission) {
        return checkSelfPermission(permission) == 0;
    }

    void lookup(long time, String knownNumber) {
        String number = knownNumber == null ? "" : knownNumber;
        if (has(android.Manifest.permission.READ_CALL_LOG)) {
            try (Cursor cursor = getContentResolver().query(
                    CallLog.Calls.CONTENT_URI,
                    new String[]{CallLog.Calls.NUMBER, CallLog.Calls.DATE},
                    CallLog.Calls.DATE + " BETWEEN ? AND ? AND " + CallLog.Calls.TYPE + " IN (1,3,5,6)",
                    new String[]{Long.toString(time - 5000), Long.toString(time + 8000)},
                    CallLog.Calls.DATE + " DESC")) {
                if (cursor != null && cursor.moveToFirst()) {
                    String logged = cursor.getString(0);
                    if (logged != null && !logged.isEmpty()) {
                        number = logged;
                    }
                }
            } catch (RuntimeException ignored) {
            }
        }
        String name = "";
        if (!number.isEmpty() && has(android.Manifest.permission.READ_CONTACTS)) {
            try (Cursor cursor = getContentResolver().query(
                    Uri.withAppendedPath(ContactsContract.PhoneLookup.CONTENT_FILTER_URI, Uri.encode(number)),
                    new String[]{ContactsContract.PhoneLookup.DISPLAY_NAME},
                    null, null, null)) {
                if (cursor != null && cursor.moveToFirst()) {
                    String found = cursor.getString(0);
                    if (found != null) {
                        name = found;
                    }
                }
            } catch (RuntimeException ignored) {
            }
        }
        History.updateCaller(this, time, name, number);
    }

    @Override
    public void onDestroy() {
        if (registered) {
            unregisterReceiver(receiver);
            registered = false;
        }
        if (running) {
            running = false;
            if (flow.phase == Flow.Phase.PLAY) {
                finish("Avtomatik javob o‘chirildi");
            } else {
                close("Avtomatik javob o‘chirildi");
            }
            note = "Avtomatik javob o‘chiq";
        }
        h.removeCallbacksAndMessages(null);
        stopForeground(STOP_FOREGROUND_REMOVE);
        super.onDestroy();
    }
}
