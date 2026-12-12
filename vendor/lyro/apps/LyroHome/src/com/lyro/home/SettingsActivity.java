package com.lyro.home;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.provider.Settings;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

public final class SettingsActivity extends Activity {
    private int background;
    private int panel;
    private int muted;
    private int accent;
    private int primaryText;
    private int secondaryText;
    private int searchSurface;
    private LinearLayout listContainer;
    private EditText searchField;

    private final List<SettingItem> items = new ArrayList<>();

    private static final class SettingItem {
        final String group;
        final String title;
        final String summary;
        final String symbol;
        final String action;

        SettingItem(String group, String title, String summary, String symbol, String action) {
            this.group = group;
            this.title = title;
            this.summary = summary;
            this.symbol = symbol;
            this.action = action;
        }

        boolean matches(String query) {
            String content = (title + " " + summary + " " + group)
                    .toLowerCase(Locale.ROOT);
            return content.contains(query);
        }
    }

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        background = getColor(R.color.lyro_background);
        panel = getColor(R.color.lyro_panel);
        muted = getColor(R.color.lyro_muted);
        accent = getColor(R.color.lyro_accent);
        primaryText = getColor(R.color.lyro_text);
        secondaryText = getColor(R.color.lyro_text_secondary);
        searchSurface = getColor(R.color.lyro_search_surface);
        getWindow().setStatusBarColor(background);
        getWindow().setNavigationBarColor(background);
        getWindow().getDecorView().setSystemUiVisibility(0);
        populateItems();
        setContentView(buildScreen());
        renderItems("");
    }

    private void populateItems() {
        items.add(new SettingItem("Conectividad", "Wi-Fi e internet",
                "Redes, conexión y datos", "⌁", Settings.ACTION_WIFI_SETTINGS));
        items.add(new SettingItem("Conectividad", "Bluetooth",
                "Dispositivos y accesorios cercanos", "ᛒ", Settings.ACTION_BLUETOOTH_SETTINGS));
        items.add(new SettingItem("Experiencia", "Pantalla",
                "Brillo, tamaño y modo oscuro", "▣", Settings.ACTION_DISPLAY_SETTINGS));
        items.add(new SettingItem("Experiencia", "Sonido y vibración",
                "Volumen, tonos y respuesta táctil", "◖", Settings.ACTION_SOUND_SETTINGS));
        items.add(new SettingItem("Experiencia", "Notificaciones",
                "Avisos y preferencias de aplicaciones", "◉", Settings.ACTION_ALL_APPS_NOTIFICATION_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Aplicaciones",
                "Permisos, aplicaciones predeterminadas y uso", "▦", Settings.ACTION_APPLICATION_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Batería",
                "Consumo y ahorro de energía", "▰", Settings.ACTION_BATTERY_SAVER_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Seguridad",
                "Bloqueo de pantalla y protección", "◇", Settings.ACTION_SECURITY_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Acerca del dispositivo",
                "Información, versión y estado de LYRO", "ⓘ", Settings.ACTION_DEVICE_INFO_SETTINGS));
    }

    private View buildScreen() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(22), dp(18), dp(22), dp(14));
        root.setBackground(new GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                new int[]{0xFF17152B, background, 0xFF080A13}));

        LinearLayout top = new LinearLayout(this);
        top.setGravity(Gravity.CENTER_VERTICAL);
        top.setOrientation(LinearLayout.HORIZONTAL);

        TextView back = text("‹", primaryText, 31);
        back.setGravity(Gravity.CENTER);
        back.setBackground(roundRect(panel, 14));
        back.setContentDescription("Volver al inicio de LYRO");
        back.setClickable(true);
        back.setFocusable(true);
        top.addView(back, new LinearLayout.LayoutParams(dp(42), dp(42)));
        back.setOnClickListener(v -> finish());

        TextView brand = text("LYRO", primaryText, 13);
        brand.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        brand.setLetterSpacing(0.24f);
        brand.setPadding(dp(14), 0, 0, 0);
        top.addView(brand, new LinearLayout.LayoutParams(
                0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f));

        TextView version = text("OS  0.1.0", muted, 9);
        version.setLetterSpacing(0.12f);
        top.addView(version);
        root.addView(top);

        TextView heading = text("Ajustes", primaryText, 31);
        heading.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        LinearLayout.LayoutParams headingParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        headingParams.topMargin = dp(28);
        root.addView(heading, headingParams);

        TextView subtitle = text("Todo tu dispositivo, en un solo lugar.", muted, 13);
        LinearLayout.LayoutParams subtitleParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        subtitleParams.topMargin = dp(5);
        root.addView(subtitle, subtitleParams);

        searchField = new EditText(this);
        searchField.setSingleLine(true);
        searchField.setTextSize(13);
        searchField.setTextColor(primaryText);
        searchField.setHintTextColor(muted);
        searchField.setHint("Buscar en Ajustes");
        searchField.setPadding(dp(16), 0, dp(16), 0);
        searchField.setBackground(roundRect(searchSurface, 15));
        searchField.setCompoundDrawablePadding(dp(10));
        searchField.setContentDescription("Buscar ajustes del dispositivo");
        LinearLayout.LayoutParams searchParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(50));
        searchParams.topMargin = dp(20);
        searchParams.bottomMargin = dp(17);
        root.addView(searchField, searchParams);

        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(false);
        scroll.setClipToPadding(false);
        scroll.setVerticalScrollBarEnabled(false);
        listContainer = new LinearLayout(this);
        listContainer.setOrientation(LinearLayout.VERTICAL);
        scroll.addView(listContainer, new ScrollView.LayoutParams(
                ScrollView.LayoutParams.MATCH_PARENT, ScrollView.LayoutParams.WRAP_CONTENT));
        root.addView(scroll, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f));

        searchField.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int start, int count, int after) {}
            @Override public void onTextChanged(CharSequence s, int start, int before, int count) {
                renderItems(s.toString());
            }
            @Override public void afterTextChanged(Editable s) {}
        });

        TextView footer = text("LYRO OS  •  AJUSTES DEL SISTEMA", muted, 9);
        footer.setGravity(Gravity.CENTER);
        footer.setLetterSpacing(0.12f);
        LinearLayout.LayoutParams footerParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(27));
        footerParams.topMargin = dp(8);
        root.addView(footer, footerParams);
        return root;
    }

    private void renderItems(String rawQuery) {
        if (listContainer == null) return;
        String query = rawQuery == null ? "" : rawQuery.trim().toLowerCase(Locale.ROOT);
        listContainer.removeAllViews();

        String[] groups = {"Conectividad", "Experiencia", "Dispositivo"};
        int visible = 0;
        for (String group : groups) {
            List<SettingItem> matching = new ArrayList<>();
            for (SettingItem item : items) {
                if (item.group.equals(group) && (query.isEmpty() || item.matches(query))) {
                    matching.add(item);
                }
            }
            if (matching.isEmpty()) continue;

            TextView groupTitle = text(group.toUpperCase(Locale.ROOT), accent, 10);
            groupTitle.setLetterSpacing(0.15f);
            LinearLayout.LayoutParams groupParams = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            groupParams.topMargin = visible == 0 ? dp(2) : dp(20);
            groupParams.bottomMargin = dp(9);
            listContainer.addView(groupTitle, groupParams);

            for (SettingItem item : matching) {
                listContainer.addView(createRow(item));
                visible++;
            }
        }

        if (visible == 0) {
            TextView empty = text("No hay ajustes que coincidan con esa búsqueda.", muted, 13);
            empty.setGravity(Gravity.CENTER);
            empty.setPadding(dp(18), dp(28), dp(18), dp(28));
            listContainer.addView(empty);
        }
    }

    private View createRow(SettingItem item) {
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setPadding(dp(13), dp(10), dp(13), dp(10));
        row.setBackground(roundRect(panel, 17));
        row.setClickable(true);
        row.setFocusable(true);
        row.setContentDescription(item.title + ". " + item.summary);

        TextView symbol = text(item.symbol, accent, 20);
        symbol.setGravity(Gravity.CENTER);
        symbol.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        symbol.setBackground(roundRect(0x263B2C7D, 13));
        row.addView(symbol, new LinearLayout.LayoutParams(dp(43), dp(43)));

        LinearLayout copy = new LinearLayout(this);
        copy.setOrientation(LinearLayout.VERTICAL);
        copy.setPadding(dp(13), 0, dp(8), 0);
        TextView title = text(item.title, primaryText, 13);
        title.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        copy.addView(title);

        TextView summary = text(item.summary, secondaryText, 10);
        summary.setMaxLines(2);
        LinearLayout.LayoutParams summaryParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        summaryParams.topMargin = dp(4);
        copy.addView(summary, summaryParams);
        row.addView(copy, new LinearLayout.LayoutParams(0,
                LinearLayout.LayoutParams.WRAP_CONTENT, 1f));

        TextView arrow = text("›", muted, 23);
        arrow.setGravity(Gravity.CENTER);
        row.addView(arrow, new LinearLayout.LayoutParams(dp(20), dp(36)));

        LinearLayout.LayoutParams rowParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        rowParams.bottomMargin = dp(7);
        row.setOnClickListener(v -> openSystemPanel(item));
        row.setMinimumHeight(dp(68));
        row.setElevation(dp(1));
        row.setTag(item.action);
        row.setLayoutParams(rowParams);
        return row;
    }

    private void openSystemPanel(SettingItem item) {
        try {
            startActivity(new Intent(item.action));
        } catch (Exception exception) {
            try {
                startActivity(new Intent(Settings.ACTION_SETTINGS));
                Toast.makeText(this, "Se han abierto los ajustes generales.", Toast.LENGTH_SHORT).show();
            } catch (Exception ignored) {
                Toast.makeText(this, "Este panel no está disponible en esta compilación.",
                        Toast.LENGTH_LONG).show();
            }
        }
    }

    private TextView text(String value, int color, float size) {
        TextView view = new TextView(this);
        view.setText(value);
        view.setTextColor(color);
        view.setTextSize(size);
        return view;
    }

    private GradientDrawable roundRect(int color, int radiusDp) {
        GradientDrawable shape = new GradientDrawable();
        shape.setColor(color);
        shape.setCornerRadius(dp(radiusDp));
        return shape;
    }

    private int dp(float value) {
        return (int) (value * getResources().getDisplayMetrics().density + 0.5f);
    }
}
