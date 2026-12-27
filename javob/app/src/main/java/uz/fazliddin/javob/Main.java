package uz.fazliddin.javob;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.drawable.GradientDrawable;
import android.media.MediaPlayer;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Locale;

public class Main extends Activity {
    Button arm;
    LinearLayout history;
    Button listen;
    MediaPlayer player;
    TextView greetingMeta;
    TextView state;
    final Handler h = new Handler(Looper.getMainLooper());
    final int dark = 0xFF083F39;
    final int green = 0xFF0A7A62;
    final Runnable refresh = new Runnable() {
        @Override
        public void run() {
            state.setText(Auto.note);
            arm.setText(Auto.running ? "Avtomatik javobni o‘chirish" : "Avtomatik javobni yoqish");
            bg(arm, Auto.running ? 0xFFA03B24 : green);
            listen.setEnabled(!Auto.running);
            h.postDelayed(this, 600L);
        }
    };
    final SharedPreferences.OnSharedPreferenceChangeListener changed = (prefs, key) -> render();

    int dp(int value) {
        return Math.round(getResources().getDisplayMetrics().density * value);
    }

    boolean has(String permission) {
        return checkSelfPermission(permission) == 0;
    }

    void bg(View view, int color) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(color);
        drawable.setCornerRadius(dp(18));
        view.setBackground(drawable);
    }

    LinearLayout box(LinearLayout parent, int color) {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(dp(17), dp(16), dp(17), dp(16));
        bg(box, color);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, -2);
        params.bottomMargin = dp(14);
        parent.addView(box, params);
        return box;
    }

    TextView label(LinearLayout parent, String text, int size, int color) {
        TextView view = new TextView(this);
        view.setText(text);
        view.setTextSize(size);
        view.setTextColor(color);
        view.setPadding(0, 0, 0, dp(9));
        parent.addView(view);
        return view;
    }

    Button btn(LinearLayout parent, String text, int background, int foreground) {
        Button button = new Button(this);
        button.setAllCaps(false);
        button.setText(text);
        button.setTextColor(foreground);
        bg(button, background);
        parent.addView(button, new LinearLayout.LayoutParams(-1, -2));
        return button;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (!History.setupDone(this)) {
            startActivity(new Intent(this, Setup.class));
        }
        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(0xFFF4F3F2);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        scroll.addView(root);
        root.setPadding(dp(16), dp(48), dp(16), dp(54));
        setContentView(scroll);

        label(root, "Javob", 32, dark).setTypeface(null, 1);
        label(root, "FAZLIDDIN    /    AVTOMATIK JAVOB", 12, green);

        LinearLayout greeting = box(root, dark);
        greetingMeta = label(greeting, "Salomlashuv", 21, 0xFFFFFFFF);
        label(greeting, "Assalomu alaykum. Fazliddin hozir band, qo‘ng‘irog‘ingizga javob bera olmaydi. Birozdan so‘ng o‘zi sizga qo‘ng‘iroq qiladi. Rahmat.", 16, 0xFFD4EDE4);
        listen = btn(greeting, "▶   Tinglash", 0xFF92F3C5, dark);
        listen.setOnClickListener(v -> {
            if (player != null) {
                stopAudio();
            } else {
                preview();
            }
        });

        LinearLayout status = box(root, 0xFFFFFFFF);
        state = label(status, Auto.note, 20, dark);
        label(status, "Har bir kiruvchi qo‘ng‘iroq uchun 5 soniya kutadi, keyin javob beradi. Yozuv tugagach aloqa uziladi.", 15, dark);
        label(status, "HyperOS’dagi avtomatik javobni o‘chirib qo‘ying. Autostart va batareya cheklovisiz rejim xizmat yashashi uchun kerak.", 15, dark);
        label(status, "Mikrofon ochiladi. Atrofdagi gaplar eshitilishi mumkin. Yozuv telefonda yangraydi, narigi tomonga yetishi kafolatlanmaydi.", 14, 0xFF5C6B66);
        arm = btn(status, "Avtomatik javobni yoqish", green, 0xFFFFFFFF);
        arm.setOnClickListener(v -> toggle());

        btn(root, "Sozlash va HyperOS eslatmalari", 0xFFD4EDE4, dark).setOnClickListener(v ->
                startActivity(new Intent(this, Setup.class)));
        label(root, "Telefon qayta ishga tushsa, yoqilgan xizmat qayta ishga tushishi mumkin. HyperOS to‘xtatsa, ilovadan qayta yoqing.", 14, dark);
        btn(root, "Raqam va ism uchun ruxsat", 0xFFD4EDE4, dark).setOnClickListener(v ->
                requestPermissions(new String[]{
                        android.Manifest.permission.READ_CALL_LOG,
                        android.Manifest.permission.READ_CONTACTS
                }, 2));
        label(root, "Ruxsat ixtiyoriy. Tarix telefonda saqlanadi. Oxirgi 100 ta yozuv ko‘rsatiladi.", 14, dark);
        history = box(root, 0xFFFFFFFF);
        btn(root, "Tarixni tozalash", 0xFFF4F3F2, green).setOnClickListener(v ->
                new AlertDialog.Builder(this)
                        .setMessage("Ilovadagi qo‘ng‘iroqlar tarixi o‘chirilsinmi?")
                        .setPositiveButton("Ha", (d, w) -> {
                            History.clear(this);
                            render();
                        })
                        .setNegativeButton("Yo‘q", null)
                        .show());
        fillGreetingDuration();
        render();
    }

    void fillGreetingDuration() {
        MediaPlayer probe = MediaPlayer.create(this, R.raw.fazliddin);
        if (probe == null) {
            greetingMeta.setText("Salomlashuv");
            return;
        }
        int seconds = Math.max(1, Math.round(probe.getDuration() / 1000f));
        probe.release();
        greetingMeta.setText("Salomlashuv   ·   0:" + (seconds < 10 ? "0" : "") + seconds);
    }

    void toggle() {
        if (Auto.running) {
            History.setEnabled(this, false);
            stopService(new Intent(this, Auto.class));
            return;
        }
        stopAudio();
        new AlertDialog.Builder(this)
                .setTitle("Har bir qo‘ng‘iroqqa javob berilsinmi?")
                .setMessage("Noma’lum raqamlar ham 5 soniyadan keyin avtomatik ochilishi mumkin. Mikrofon atrofdagi ovozlarni uzatadi. Yozuv suhbatdoshga yetishi kafolatlanmaydi. Bildirishnoma yoki ilova orqali o‘chirishingiz mumkin.")
                .setNegativeButton("Bekor qilish", null)
                .setPositiveButton("Yoqish", (d, w) -> requestAndStart())
                .show();
    }

    void requestAndStart() {
        if (!has(android.Manifest.permission.READ_PHONE_STATE)
                || !has(android.Manifest.permission.ANSWER_PHONE_CALLS)
                || !has(android.Manifest.permission.POST_NOTIFICATIONS)) {
            requestPermissions(new String[]{
                    android.Manifest.permission.READ_PHONE_STATE,
                    android.Manifest.permission.ANSWER_PHONE_CALLS,
                    android.Manifest.permission.POST_NOTIFICATIONS
            }, 1);
        } else {
            begin();
        }
    }

    void begin() {
        if (!has(android.Manifest.permission.READ_PHONE_STATE)
                || !has(android.Manifest.permission.ANSWER_PHONE_CALLS)
                || !has(android.Manifest.permission.POST_NOTIFICATIONS)) {
            Auto.note = "Telefon va bildirishnoma ruxsatlari kerak";
            return;
        }
        try {
            startForegroundService(new Intent(this, Auto.class));
        } catch (RuntimeException e) {
            Auto.note = "Xizmat ishga tushmadi";
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == 1) {
            begin();
        } else {
            Toast.makeText(this, has(android.Manifest.permission.READ_CALL_LOG)
                    ? "Raqamga ruxsat berildi"
                    : "Raqamga ruxsat yo‘q. Vaqt saqlanadi.", Toast.LENGTH_LONG).show();
            render();
        }
    }

    void preview() {
        try {
            player = MediaPlayer.create(this, R.raw.fazliddin);
            player.setOnCompletionListener(mp -> stopAudio());
            player.start();
            listen.setText("■   To‘xtatish");
        } catch (RuntimeException e) {
            stopAudio();
        }
    }

    void stopAudio() {
        if (player != null) {
            player.release();
            player = null;
        }
        if (listen != null) {
            listen.setText("▶   Tinglash");
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        refresh.run();
        render();
        History.prefs(this).registerOnSharedPreferenceChangeListener(changed);
    }

    @Override
    protected void onPause() {
        h.removeCallbacks(refresh);
        stopAudio();
        History.prefs(this).unregisterOnSharedPreferenceChangeListener(changed);
        super.onPause();
    }

    void render() {
        if (history == null) {
            return;
        }
        history.removeAllViews();
        label(history, "Qo‘ng‘iroqlar", 20, dark);
        List<History.Entry> entries = History.list(this);
        if (entries.isEmpty()) {
            label(history, "Hozircha qo‘ng‘iroqlar yo‘q", 15, green);
            return;
        }
        SimpleDateFormat format = new SimpleDateFormat("dd.MM.yyyy  HH:mm:ss", Locale.US);
        for (History.Entry entry : entries) {
            String title = !entry.name.isEmpty() ? entry.name
                    : !entry.number.isEmpty() ? entry.number
                    : "Noma’lum qo‘ng‘iroq";
            label(history, title, 17, dark).setTypeface(null, 1);
            if (!entry.number.isEmpty() && !entry.number.equals(title)) {
                label(history, entry.number, 15, dark);
            } else if (entry.number.isEmpty()) {
                label(history, "Raqam noma’lum", 15, 0xFF5C6B66);
            }
            label(history, format.format(new Date(entry.time)), 14, green);
            if (!entry.status.isEmpty()) {
                label(history, entry.status, 14, 0xFF5C6B66);
            }
        }
    }
}
