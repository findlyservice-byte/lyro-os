package com.lyro.home;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Typeface;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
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
        final String iconName;
        final String action;

        SettingItem(String group, String title, String summary, String iconName, String action) {
            this.group = group;
            this.title = title;
            this.summary = summary;
            this.iconName = iconName;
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
                "Redes, conexión y datos", "wifi", Settings.ACTION_WIFI_SETTINGS));
        items.add(new SettingItem("Conectividad", "Bluetooth",
                "Dispositivos y accesorios cercanos", "bluetooth", Settings.ACTION_BLUETOOTH_SETTINGS));
        items.add(new SettingItem("Experiencia", "Pantalla",
                "Brillo, tamaño y modo oscuro", "display", Settings.ACTION_DISPLAY_SETTINGS));
        items.add(new SettingItem("Experiencia", "Sonido y vibración",
                "Volumen, tonos y respuesta táctil", "sound", Settings.ACTION_SOUND_SETTINGS));
        items.add(new SettingItem("Experiencia", "Notificaciones",
                "Avisos y preferencias de aplicaciones", "notifications", "android.settings.NOTIFICATION_SETTINGS"));
        items.add(new SettingItem("Experiencia", "Accesibilidad",
                "Tamaño del texto, lector de pantalla y controles", "accessibility",
                Settings.ACTION_ACCESSIBILITY_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Aplicaciones",
                "Permisos, aplicaciones predeterminadas y uso", "apps", Settings.ACTION_APPLICATION_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Batería",
                "Consumo y ahorro de energía", "battery", Settings.ACTION_BATTERY_SAVER_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Ubicación",
                "Servicios de ubicación y precisión", "location",
                Settings.ACTION_LOCATION_SOURCE_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Seguridad",
                "Bloqueo de pantalla y protección", "security", Settings.ACTION_SECURITY_SETTINGS));
        items.add(new SettingItem("Dispositivo", "Acerca del dispositivo",
                "Información, versión y estado de LYRO", "info", Settings.ACTION_DEVICE_INFO_SETTINGS));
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
        back.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                finish();
            }
        });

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

    private View createRow(final SettingItem item) {
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setPadding(dp(13), dp(10), dp(13), dp(10));
        row.setBackground(roundRect(panel, 17));
        row.setClickable(true);
        row.setFocusable(true);
        row.setContentDescription(item.title + ". " + item.summary);

        SettingsIconView symbol = new SettingsIconView(this, item.iconName, accent);
        symbol.setBackground(roundRect(0x263B2C7D, 13));
        symbol.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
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
        row.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                openSystemPanel(item);
            }
        });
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


    /**
     * Crisp, original line icons drawn natively so Settings never depends on
     * platform emoji fonts or inconsistent Unicode symbol glyphs.
     */
    private static final class SettingsIconView extends View {
        private final String icon;
        private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path path = new Path();
        private final int tint;

        SettingsIconView(Activity context, String icon, int tint) {
            super(context);
            this.icon = icon;
            this.tint = tint;
        }

        @Override
        protected void onDraw(Canvas canvas) {
            super.onDraw(canvas);
            float unit = Math.min(getWidth(), getHeight()) / 24f;
            canvas.save();
            canvas.translate((getWidth() - 24f * unit) / 2f, (getHeight() - 24f * unit) / 2f);
            canvas.scale(unit, unit);
            paint.setColor(tint);
            paint.setStrokeWidth(1.75f);
            paint.setStrokeCap(Paint.Cap.ROUND);
            paint.setStrokeJoin(Paint.Join.ROUND);
            paint.setStyle(Paint.Style.STROKE);
            paint.setPathEffect(null);
            path.reset();

            switch (icon) {
                case "wifi":
                    path.moveTo(3.2f, 8.7f);
                    path.quadTo(12f, 1.8f, 20.8f, 8.7f);
                    path.moveTo(6.7f, 12.2f);
                    path.quadTo(12f, 8f, 17.3f, 12.2f);
                    path.moveTo(10f, 15.5f);
                    path.quadTo(12f, 13.9f, 14f, 15.5f);
                    canvas.drawPath(path, paint);
                    paint.setStyle(Paint.Style.FILL);
                    canvas.drawCircle(12f, 19.1f, 1.15f, paint);
                    break;
                case "bluetooth":
                    path.moveTo(12f, 2.5f);
                    path.lineTo(12f, 21.5f);
                    path.moveTo(7f, 6.5f);
                    path.lineTo(17f, 17.5f);
                    path.lineTo(12f, 21.5f);
                    path.lineTo(12f, 14.2f);
                    path.lineTo(17f, 6.5f);
                    path.lineTo(12f, 2.5f);
                    path.lineTo(7f, 9f);
                    canvas.drawPath(path, paint);
                    break;
                case "display":
                    canvas.drawRoundRect(new RectF(3f, 3.5f, 21f, 17.5f), 2f, 2f, paint);
                    path.moveTo(8f, 21f); path.lineTo(16f, 21f);
                    path.moveTo(12f, 17.5f); path.lineTo(12f, 21f);
                    canvas.drawPath(path, paint);
                    break;
                case "sound":
                    path.moveTo(3f, 9f); path.lineTo(7f, 9f);
                    path.lineTo(12f, 5f); path.lineTo(12f, 19f);
                    path.lineTo(7f, 15f); path.lineTo(3f, 15f); path.close();
                    canvas.drawPath(path, paint);
                    canvas.drawArc(new RectF(10f, 7f, 19f, 17f), -60f, 120f, false, paint);
                    canvas.drawArc(new RectF(10f, 3.5f, 23f, 20.5f), -58f, 116f, false, paint);
                    break;
                case "notifications":
                    path.moveTo(5f, 17f);
                    path.quadTo(7f, 14.5f, 7f, 10.5f);
                    path.cubicTo(7f, 3.2f, 17f, 3.2f, 17f, 10.5f);
                    path.quadTo(17f, 14.5f, 19f, 17f);
                    path.close();
                    canvas.drawPath(path, paint);
                    canvas.drawLine(4.5f, 17f, 19.5f, 17f, paint);
                    canvas.drawArc(new RectF(9f, 18f, 15f, 22f), 0f, 180f, false, paint);
                    break;
                case "apps":
                    canvas.drawRoundRect(new RectF(3f, 3f, 10f, 10f), 1.4f, 1.4f, paint);
                    canvas.drawRoundRect(new RectF(14f, 3f, 21f, 10f), 1.4f, 1.4f, paint);
                    canvas.drawRoundRect(new RectF(3f, 14f, 10f, 21f), 1.4f, 1.4f, paint);
                    canvas.drawRoundRect(new RectF(14f, 14f, 21f, 21f), 1.4f, 1.4f, paint);
                    break;
                case "battery":
                    canvas.drawRoundRect(new RectF(3f, 6f, 19f, 18f), 2f, 2f, paint);
                    canvas.drawRoundRect(new RectF(19.5f, 10f, 21.5f, 14f), 0.8f, 0.8f, paint);
                    path.moveTo(12.5f, 7.8f); path.lineTo(9f, 12.5f);
                    path.lineTo(12f, 12.5f); path.lineTo(10.8f, 16.2f);
                    canvas.drawPath(path, paint);
                    break;
                case "security":
                    path.moveTo(12f, 2.7f);
                    path.lineTo(20f, 5.7f);
                    path.lineTo(19f, 13.7f);
                    path.quadTo(17.5f, 18.5f, 12f, 21f);
                    path.quadTo(6.5f, 18.5f, 5f, 13.7f);
                    path.lineTo(4f, 5.7f);
                    path.close();
                    canvas.drawPath(path, paint);
                    path.reset();
                    path.moveTo(8.5f, 12f); path.lineTo(10.8f, 14.3f);
                    path.lineTo(15.8f, 9.3f);
                    canvas.drawPath(path, paint);
                    break;
                case "location":
                    path.moveTo(12f, 21f);
                    path.cubicTo(9f, 17f, 5f, 13f, 5f, 9f);
                    path.cubicTo(5f, 5f, 8f, 2.5f, 12f, 2.5f);
                    path.cubicTo(16f, 2.5f, 19f, 5f, 19f, 9f);
                    path.cubicTo(19f, 13f, 15f, 17f, 12f, 21f);
                    canvas.drawPath(path, paint);
                    canvas.drawCircle(12f, 9f, 2.5f, paint);
                    break;
                case "accessibility":
                    canvas.drawCircle(12f, 4.5f, 2.1f, paint);
                    path.moveTo(12f, 7f);
                    path.lineTo(12f, 14f);
                    path.moveTo(5f, 9f);
                    path.lineTo(19f, 9f);
                    path.moveTo(12f, 14f);
                    path.lineTo(7.5f, 21f);
                    path.moveTo(12f, 14f);
                    path.lineTo(16.5f, 21f);
                    canvas.drawPath(path, paint);
                    break;
                case "info":
                    canvas.drawCircle(12f, 12f, 9f, paint);
                    canvas.drawLine(12f, 10.5f, 12f, 16.5f, paint);
                    paint.setStyle(Paint.Style.FILL);
                    canvas.drawCircle(12f, 7.3f, 1.1f, paint);
                    break;
                default:
                    canvas.drawCircle(12f, 12f, 8.5f, paint);
                    break;
            }
            canvas.restore();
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
