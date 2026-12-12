package com.lyro.home;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.provider.Settings;
import android.content.SharedPreferences;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

/**
 * LYRO's first-run experience. It is shown by the native HOME activity while
 * Android reports that either the device or the current user is not provisioned.
 */
public final class SetupActivity extends Activity {
    static final String PREFERENCES_NAME = "lyro_setup";
    static final String KEY_SETUP_COMPLETE = "complete";

    private int step = 0;
    private int background;
    private int panel;
    private int accent;
    private int primaryText;
    private int muted;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        background = getColor(R.color.lyro_background);
        panel = getColor(R.color.lyro_panel);
        accent = getColor(R.color.lyro_accent);
        primaryText = getColor(R.color.lyro_text);
        muted = getColor(R.color.lyro_muted);
        if (state != null) {
            step = state.getInt("setup_step", 0);
        }
        getWindow().setStatusBarColor(background);
        getWindow().setNavigationBarColor(background);
        render();
    }

    @Override
    protected void onSaveInstanceState(Bundle outState) {
        outState.putInt("setup_step", step);
        super.onSaveInstanceState(outState);
    }

    private void render() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(26), dp(28), dp(26), dp(22));
        root.setBackground(new GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                new int[]{0xFF17152B, background, 0xFF080A13}));

        LinearLayout brandRow = new LinearLayout(this);
        brandRow.setGravity(Gravity.CENTER_VERTICAL);
        TextView wordmark = new TextView(this);
        wordmark.setText("LYRO");
        wordmark.setTextColor(primaryText);
        wordmark.setTextSize(15);
        wordmark.setLetterSpacing(0.28f);
        wordmark.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        brandRow.addView(wordmark, new LinearLayout.LayoutParams(0,
                LinearLayout.LayoutParams.WRAP_CONTENT, 1f));

        TextView edition = new TextView(this);
        edition.setText("FIRST LIGHT");
        edition.setTextColor(muted);
        edition.setTextSize(9);
        edition.setLetterSpacing(0.16f);
        brandRow.addView(edition);
        root.addView(brandRow);

        LinearLayout progress = new LinearLayout(this);
        progress.setOrientation(LinearLayout.HORIZONTAL);
        LinearLayout.LayoutParams progressParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(3));
        progressParams.topMargin = dp(34);
        progressParams.bottomMargin = dp(30);
        root.addView(progress, progressParams);
        for (int i = 0; i < 3; i++) {
            View segment = new View(this);
            segment.setBackground(roundRect(i <= step ? accent : 0x3DFFFFFF, 3));
            LinearLayout.LayoutParams segmentParams = new LinearLayout.LayoutParams(0,
                    dp(3), 1f);
            if (i > 0) segmentParams.leftMargin = dp(6);
            progress.addView(segment, segmentParams);
        }

        TextView counter = text("CONFIGURACIÓN  0" + (step + 1) + " / 03", accent, 10);
        counter.setLetterSpacing(0.13f);
        root.addView(counter);

        TextView title = text(titleForStep(), primaryText, 31);
        title.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        title.setLineSpacing(dp(2), 1f);
        LinearLayout.LayoutParams titleParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        titleParams.topMargin = dp(15);
        root.addView(title, titleParams);

        TextView description = text(descriptionForStep(), muted, 15);
        description.setLineSpacing(dp(6), 1f);
        LinearLayout.LayoutParams descriptionParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        descriptionParams.topMargin = dp(12);
        root.addView(description, descriptionParams);

        if (step == 1) {
            LinearLayout gestures = new LinearLayout(this);
            gestures.setOrientation(LinearLayout.VERTICAL);
            gestures.setPadding(dp(16), dp(6), dp(16), dp(6));
            gestures.setBackground(roundRect(panel, 19));
            LinearLayout.LayoutParams gesturesParams = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            gesturesParams.topMargin = dp(27);
            root.addView(gestures, gesturesParams);
            addGestureRow(gestures, "01", "Volver atrás",
                    "Pulsa el botón Atrás del teléfono.");
            addGestureRow(gestures, "02", "Ir al inicio",
                    "Pulsa el botón físico Inicio para volver a LYRO.");
            addGestureRow(gestures, "03", "Aplicaciones recientes",
                    "Pulsa el botón Recientes para cambiar de aplicación.");
        } else if (step == 2) {
            TextView readyMark = text("✓", accent, 38);
            readyMark.setGravity(Gravity.CENTER);
            readyMark.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
            readyMark.setBackground(roundRect(panel, 24));
            LinearLayout.LayoutParams markParams = new LinearLayout.LayoutParams(dp(76), dp(76));
            markParams.topMargin = dp(28);
            root.addView(readyMark, markParams);

            TextView summary = text("Tu LYRO está preparado. Ya puedes entrar y empezar a utilizar el dispositivo.",
                    primaryText, 14);
            summary.setLineSpacing(dp(5), 1f);
            LinearLayout.LayoutParams summaryParams = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            summaryParams.topMargin = dp(18);
            root.addView(summary, summaryParams);
        }

        View spacer = new View(this);
        root.addView(spacer, new LinearLayout.LayoutParams(1, 0, 1f));

        TextView action = text(actionForStep(), 0xFFFFFFFF, 14);
        action.setGravity(Gravity.CENTER);
        action.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        action.setLetterSpacing(0.04f);
        action.setBackground(roundRect(accent, 17));
        action.setFocusable(true);
        action.setClickable(true);
        action.setContentDescription(actionForStep());
        action.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                if (step < 2) {
                    step++;
                    render();
                } else {
                    completeSetup();
                }
            }
        });
        root.addView(action, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(54)));

        TextView footer = text("LYRO OS  •  0.1.0", muted, 9);
        footer.setGravity(Gravity.CENTER);
        footer.setLetterSpacing(0.14f);
        LinearLayout.LayoutParams footerParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(30));
        footerParams.topMargin = dp(10);
        root.addView(footer, footerParams);

        setContentView(root);
    }

    private String titleForStep() {
        switch (step) {
            case 0: return "Tu dispositivo.\nTu manera.";
            case 1: return "Controla tu\ndispositivo.";
            default: return "Todo listo.";
        }
    }

    private String descriptionForStep() {
        switch (step) {
            case 0:
                return "Te damos la bienvenida a LYRO. Vamos a preparar lo esencial para que puedas empezar.";
            case 1:
                return "Tu Galaxy Grand Prime utiliza botones físicos de navegación. Estas son las tres acciones esenciales.";
            default:
                return "La configuración inicial ha terminado. Tu espacio ya está preparado.";
        }
    }

    private String actionForStep() {
        if (step == 0) return "COMENZAR";
        if (step == 1) return "CONTINUAR";
        return "ENTRAR EN LYRO";
    }

    private void addGestureRow(LinearLayout parent, String number,
                               String heading, String detail) {
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setPadding(0, dp(13), 0, dp(13));
        TextView marker = text(number, accent, 11);
        marker.setGravity(Gravity.CENTER);
        marker.setBackground(roundRect(0x263B2C7D, 10));
        row.addView(marker, new LinearLayout.LayoutParams(dp(38), dp(38)));

        LinearLayout copy = new LinearLayout(this);
        copy.setOrientation(LinearLayout.VERTICAL);
        copy.setPadding(dp(13), 0, 0, 0);
        TextView title = text(heading, primaryText, 13);
        title.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        copy.addView(title);
        TextView subtitle = text(detail, muted, 11);
        subtitle.setLineSpacing(dp(2), 1f);
        LinearLayout.LayoutParams subtitleParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        subtitleParams.topMargin = dp(3);
        copy.addView(subtitle, subtitleParams);
        row.addView(copy, new LinearLayout.LayoutParams(0,
                LinearLayout.LayoutParams.WRAP_CONTENT, 1f));
        parent.addView(row);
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

    private void completeSetup() {
        // Always persist LYRO's own setup state first. This makes the launcher
        // usable when installed as a regular APK, where Android correctly denies
        // privileged WRITE_SECURE_SETTINGS access.
        SharedPreferences preferences = getSharedPreferences(PREFERENCES_NAME, MODE_PRIVATE);
        boolean saved = preferences.edit()
                .putBoolean(KEY_SETUP_COMPLETE, true)
                .commit();
        if (!saved) {
            Toast.makeText(this,
                    "No se pudo guardar la configuración de LYRO. Inténtalo de nuevo.",
                    Toast.LENGTH_LONG).show();
            return;
        }

        boolean androidProvisioned = false;
        try {
            boolean deviceReady = Settings.Global.putInt(
                    getContentResolver(), Settings.Global.DEVICE_PROVISIONED, 1);
            boolean userReady = Settings.Secure.putInt(
                    getContentResolver(), "user_setup_complete", 1);
            androidProvisioned = deviceReady && userReady;
        } catch (SecurityException ignored) {
            // Expected for a standalone APK. Native system builds grant this
            // permission to the platform-signed privileged LYRO package.
        }

        if (!androidProvisioned) {
            Toast.makeText(this,
                    "Configuración de LYRO guardada.",
                    Toast.LENGTH_SHORT).show();
        }

        Intent home = new Intent(this, HomeActivity.class);
        home.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP);
        startActivity(home);
        finish();
    }
}
