package uz.fazliddin.javob;

import android.content.Context;
import android.content.SharedPreferences;
import org.json.JSONException;
import org.json.JSONObject;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;

final class History {
    static final String PREFS = "javob";
    static final int LIMIT = 100;

    static final class Entry {
        final long time;
        final String name;
        final String number;
        final String status;

        Entry(long time, String name, String number, String status) {
            this.time = time;
            this.name = name == null ? "" : name;
            this.number = number == null ? "" : number;
            this.status = status == null ? "" : status;
        }
    }

    private History() {}

    static SharedPreferences prefs(Context context) {
        return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    static void save(Context context, long time, String name, String number, String status) {
        try {
            JSONObject json = new JSONObject();
            json.put("name", name == null ? "" : name);
            json.put("number", number == null ? "" : number);
            json.put("status", status == null ? "" : status);
            SharedPreferences prefs = prefs(context);
            prefs.edit().putString(Long.toString(time), json.toString()).apply();
            trim(prefs);
        } catch (JSONException ignored) {
        }
    }

    static void updateCaller(Context context, long time, String name, String number) {
        SharedPreferences prefs = prefs(context);
        String raw = prefs.getString(Long.toString(time), null);
        if (raw == null) {
            return;
        }
        Entry current = parse(time, raw);
        save(context, time, empty(name) ? current.name : name, empty(number) ? current.number : number, current.status);
    }

    static List<Entry> list(Context context) {
        Map<String, ?> all = prefs(context).getAll();
        List<Long> keys = new ArrayList<>();
        for (String key : all.keySet()) {
            if ("enabled".equals(key) || "setup_done".equals(key)) {
                continue;
            }
            try {
                keys.add(Long.parseLong(key));
            } catch (NumberFormatException ignored) {
            }
        }
        Collections.sort(keys, Collections.reverseOrder());
        List<Entry> entries = new ArrayList<>();
        for (int i = 0; i < keys.size() && i < LIMIT; i++) {
            long time = keys.get(i);
            Object value = all.get(Long.toString(time));
            entries.add(parse(time, value == null ? "" : value.toString()));
        }
        return entries;
    }

    static void clear(Context context) {
        SharedPreferences prefs = prefs(context);
        boolean enabled = prefs.getBoolean("enabled", false);
        boolean setup = prefs.getBoolean("setup_done", false);
        prefs.edit().clear().putBoolean("enabled", enabled).putBoolean("setup_done", setup).apply();
    }

    static boolean enabled(Context context) {
        return prefs(context).getBoolean("enabled", false);
    }

    static void setEnabled(Context context, boolean enabled) {
        prefs(context).edit().putBoolean("enabled", enabled).apply();
    }

    static boolean setupDone(Context context) {
        return prefs(context).getBoolean("setup_done", false);
    }

    static void setSetupDone(Context context) {
        prefs(context).edit().putBoolean("setup_done", true).apply();
    }

    private static void trim(SharedPreferences prefs) {
        Map<String, ?> all = prefs.getAll();
        List<Long> keys = new ArrayList<>();
        for (String key : all.keySet()) {
            try {
                keys.add(Long.parseLong(key));
            } catch (NumberFormatException ignored) {
            }
        }
        if (keys.size() <= LIMIT) {
            return;
        }
        Collections.sort(keys);
        SharedPreferences.Editor editor = prefs.edit();
        for (int i = 0; i < keys.size() - LIMIT; i++) {
            editor.remove(Long.toString(keys.get(i)));
        }
        editor.apply();
    }

    private static Entry parse(long time, String raw) {
        try {
            JSONObject json = new JSONObject(raw);
            return new Entry(time, json.optString("name"), json.optString("number"), json.optString("status"));
        } catch (JSONException e) {
            return new Entry(time, "", "", raw);
        }
    }

    private static boolean empty(String value) {
        return value == null || value.isEmpty();
    }
}
