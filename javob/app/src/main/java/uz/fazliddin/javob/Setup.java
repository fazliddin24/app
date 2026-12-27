package uz.fazliddin.javob;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.provider.Settings;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

public class Setup extends Activity {
    final int dark = 0xFF083F39;
    final int green = 0xFF0A7A62;
    final int paper = 0xFFF4F3F2;

    int dp(int value) {
        return Math.round(getResources().getDisplayMetrics().density * value);
    }

    void bg(View view, int color) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(color);
        drawable.setCornerRadius(dp(18));
        view.setBackground(drawable);
    }

    TextView label(LinearLayout parent, String text, int size, int color) {
        TextView view = new TextView(this);
        view.setText(text);
        view.setTextSize(size);
        view.setTextColor(color);
        view.setPadding(0, 0, 0, dp(10));
        parent.addView(view);
        return view;
    }

    Button button(LinearLayout parent, String text, int background, int foreground) {
        Button view = new Button(this);
        view.setAllCaps(false);
        view.setText(text);
        view.setTextColor(foreground);
        bg(view, background);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, -2);
        params.bottomMargin = dp(10);
        parent.addView(view, params);
        return view;
    }

    LinearLayout card(LinearLayout parent) {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(dp(17), dp(16), dp(17), dp(16));
        bg(box, 0xFFFFFFFF);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, -2);
        params.bottomMargin = dp(14);
        parent.addView(box, params);
        return box;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(paper);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(16), dp(48), dp(16), dp(54));
        scroll.addView(root);
        setContentView(scroll);

        label(root, "Sozlash", 32, dark).setTypeface(null, 1);
        label(root, "HyperOS va Android 15 uchun", 14, green);

        LinearLayout permissions = card(root);
        label(permissions, "Kerakli ruxsatlar", 20, dark);
        label(permissions, "Telefon holati, qo‘ng‘iroqqa javob berish va bildirishnoma majburiy. Jurnal va kontaktlar ixtiyoriy: ular ism va raqamni tarixda ko‘rsatadi.", 15, dark);
        button(permissions, "Ruxsatlarni so‘rash", green, 0xFFFFFFFF).setOnClickListener(v ->
                requestPermissions(new String[]{
                        android.Manifest.permission.READ_PHONE_STATE,
                        android.Manifest.permission.ANSWER_PHONE_CALLS,
                        android.Manifest.permission.POST_NOTIFICATIONS,
                        android.Manifest.permission.READ_CALL_LOG,
                        android.Manifest.permission.READ_CONTACTS
                }, 1));

        LinearLayout hyper = card(root);
        label(hyper, "HyperOS sozlamalari", 20, dark);
        label(hyper, "Tizimdagi Auto-answer funksiyasini o‘chiring. Javob bilan to‘qnashadi.", 15, dark);
        label(hyper, "Ilova uchun Autostart ni yoqing. Batareya cheklovini olib tashlang: Cheklovsiz / No restrictions. Aks holda HyperOS fon xizmatini to‘xtatishi mumkin.", 15, dark);
        button(hyper, "Autostart sozlamasini ochish", 0xFFD4EDE4, dark).setOnClickListener(v -> openAutostart());
        button(hyper, "Batareya sozlamasini ochish", 0xFFD4EDE4, dark).setOnClickListener(v -> openBattery());
        button(hyper, "Ilova ma’lumotlarini ochish", 0xFFD4EDE4, dark).setOnClickListener(v -> openAppDetails());

        LinearLayout audio = card(root);
        label(audio, "Ovoz cheklovi", 20, dark);
        label(audio, "Yozuv telefonning o‘zida, oddiy media yo‘li orqali ijro etiladi. Android 15 oddiy ilovaga uyali qo‘ng‘iroqning suhbatdosh eshitadigan yo‘liga ovoz yuborishga ruxsat bermaydi. Shu sababli qo‘ng‘iroq qiluvchi salomni eshitishi kafolatlanmaydi. Mikrofon atrofdagi tovushlarni uzatishi mumkin.", 15, dark);

        button(root, "Tushundim, davom etish", green, 0xFFFFFFFF).setOnClickListener(v -> {
            History.setSetupDone(this);
            finish();
        });
    }

    void openAutostart() {
        Intent intent = new Intent();
        intent.setComponent(new ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"));
        if (!startSafely(intent)) {
            intent.setComponent(new ComponentName("com.miui.securitycenter", "com.miui.powercenter.PowerSettings"));
            if (!startSafely(intent)) {
                openAppDetails();
            }
        }
    }

    void openBattery() {
        Intent intent = new Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS);
        if (!startSafely(intent)) {
            openAppDetails();
        }
    }

    void openAppDetails() {
        Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
        intent.setData(Uri.parse("package:" + getPackageName()));
        if (!startSafely(intent)) {
            Toast.makeText(this, "Sozlamani ochib bo‘lmadi", Toast.LENGTH_SHORT).show();
        }
    }

    boolean startSafely(Intent intent) {
        try {
            startActivity(intent);
            return true;
        } catch (RuntimeException e) {
            return false;
        }
    }
}
