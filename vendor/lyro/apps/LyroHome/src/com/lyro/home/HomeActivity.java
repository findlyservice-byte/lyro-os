package com.lyro.home;

import android.app.Activity;
import android.app.ActivityManager;
import android.app.WallpaperManager;
import android.content.Intent;
import android.content.pm.ResolveInfo;
import android.graphics.Typeface;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.LayerDrawable;
import android.os.Bundle;
import android.provider.Settings;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.widget.EditText;
import android.widget.GridLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextClock;
import android.widget.TextView;
import android.widget.Toast;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;

public final class HomeActivity extends Activity {
    private int BG;
    private int PANEL;
    private int MUTED;
    private int ACCENT;
    private int WHITE;
    private int BACKDROP_TOP;
    private int BACKDROP_BOTTOM;
    private int SETTINGS_SURFACE;
    private int CARD_START;
    private int CARD_END;
    private int SECONDARY_TEXT;
    private int SEARCH_SURFACE;
    private int SEARCH_HINT;
    private int FOOTER_TEXT;
    private int ICON_SURFACE;
    private int BORDER;

    private static final class LaunchableApp {
        final ResolveInfo resolveInfo;
        final String label;
        final String normalizedLabel;

        LaunchableApp(ResolveInfo resolveInfo, String label) {
            this.resolveInfo = resolveInfo;
            this.label = label;
            this.normalizedLabel = label.toLowerCase(Locale.ROOT);
        }
    }

    private final List<LaunchableApp> installedApps = new ArrayList<>();
    private GridLayout appGrid;
    private LinearLayout homeRoot;
    private String currentQuery = "";

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);
        loadPalette();
        getWindow().setStatusBarColor(BG);
        getWindow().setNavigationBarColor(BG);
        getWindow().getDecorView().setSystemUiVisibility(0);

        // LyroHome is the first visible surface on a clean AOSP installation.
        // Show LYRO's native setup flow until Android marks device and user ready.
        if (!isSetupComplete()) {
            startActivity(new Intent(this, SetupActivity.class));
            finish();
            return;
        }

        setContentView(buildHome());
    }


    @Override
    protected void onResume() {
        super.onResume();
        if (homeRoot != null) {
            applyWallpaperBackground();
        }
        if (appGrid != null) {
            loadInstalledApps();
            renderApps(currentQuery);
        }
    }

    private boolean isSetupComplete() {
        // The native system build can also update Android's global provisioning flags.
        // A standalone launcher install has no WRITE_SECURE_SETTINGS grant, so it
        // records completion locally and remains fully usable without privileged access.
        boolean lyroReady = getSharedPreferences(
                SetupActivity.PREFERENCES_NAME, MODE_PRIVATE)
                .getBoolean(SetupActivity.KEY_SETUP_COMPLETE, false);
        if (lyroReady) return true;

        int deviceReady = Settings.Global.getInt(
                getContentResolver(), Settings.Global.DEVICE_PROVISIONED, 0);
        int userReady = Settings.Secure.getInt(
                getContentResolver(), "user_setup_complete", 0);
        return deviceReady == 1 && userReady == 1;
    }

    private boolean isLowRamDevice() {
        ActivityManager manager = (ActivityManager) getSystemService(ACTIVITY_SERVICE);
        return manager != null && manager.isLowRamDevice();
    }

    private void applyWallpaperBackground() {
        if (homeRoot == null) return;

        // Avoid decoding a large live wallpaper on memory-constrained legacy phones.
        if (isLowRamDevice()) {
            homeRoot.setBackground(new GradientDrawable(
                    GradientDrawable.Orientation.TL_BR,
                    new int[]{BACKDROP_TOP, BG, BACKDROP_BOTTOM}));
            return;
        }

        try {
            Drawable wallpaper = WallpaperManager.getInstance(this).getDrawable();
            if (wallpaper != null) {
                GradientDrawable dimLayer = new GradientDrawable(
                        GradientDrawable.Orientation.TOP_BOTTOM,
                        new int[]{0x55090A18, 0xC9090A18});
                homeRoot.setBackground(new LayerDrawable(
                        new Drawable[]{wallpaper, dimLayer}));
                return;
            }
        } catch (Exception ignored) {
            // Keep the launcher usable on devices that do not expose a wallpaper drawable.
        }

        homeRoot.setBackground(new GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                new int[]{BACKDROP_TOP, BG, BACKDROP_BOTTOM}));
    }

    private void loadPalette() {
        BG = getColor(R.color.lyro_background);
        PANEL = getColor(R.color.lyro_panel);
        MUTED = getColor(R.color.lyro_muted);
        ACCENT = getColor(R.color.lyro_accent);
        WHITE = getColor(R.color.lyro_text);
        BACKDROP_TOP = getColor(R.color.lyro_backdrop_top);
        BACKDROP_BOTTOM = getColor(R.color.lyro_backdrop_bottom);
        SETTINGS_SURFACE = getColor(R.color.lyro_settings_surface);
        CARD_START = getColor(R.color.lyro_card_start);
        CARD_END = getColor(R.color.lyro_card_end);
        SECONDARY_TEXT = getColor(R.color.lyro_text_secondary);
        SEARCH_SURFACE = getColor(R.color.lyro_search_surface);
        SEARCH_HINT = getColor(R.color.lyro_search_hint);
        FOOTER_TEXT = getColor(R.color.lyro_footer);
        ICON_SURFACE = getColor(R.color.lyro_icon_surface);
        BORDER = getColor(R.color.lyro_border);
    }

    private View buildHome() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(22), dp(18), dp(22), dp(12));
        homeRoot = root;
        applyWallpaperBackground();

        LinearLayout header = new LinearLayout(this);
        header.setGravity(Gravity.CENTER_VERTICAL);
        header.setOrientation(LinearLayout.HORIZONTAL);

        TextView wordmark = new TextView(this);
        wordmark.setText("LYRO");
        wordmark.setTextColor(WHITE);
        wordmark.setTextSize(15);
        wordmark.setLetterSpacing(0.26f);
        wordmark.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        header.addView(wordmark, new LinearLayout.LayoutParams(0,
                LinearLayout.LayoutParams.WRAP_CONTENT, 1f));

        ImageView settingsButton = new ImageView(this);
        settingsButton.setImageResource(R.drawable.lyro_ic_settings);
        settingsButton.setColorFilter(WHITE);
        settingsButton.setScaleType(ImageView.ScaleType.FIT_CENTER);
        settingsButton.setPadding(dp(11), dp(11), dp(11), dp(11));
        settingsButton.setBackground(roundRect(SETTINGS_SURFACE, 15));
        settingsButton.setContentDescription("Abrir Ajustes LYRO");
        header.addView(settingsButton, new LinearLayout.LayoutParams(dp(42), dp(42)));
        settingsButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                try {
                    startActivity(new Intent(HomeActivity.this, SettingsActivity.class));
                } catch (Exception ignored) {
                    // The system Settings app may be unavailable in a minimal product build.
                }
            }
        });
        root.addView(header);

        TextView greeting = new TextView(this);
        greeting.setText("Tu espacio. A tu manera.");
        greeting.setTextColor(WHITE);
        greeting.setTextSize(18);
        greeting.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        LinearLayout.LayoutParams greetingParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        greetingParams.topMargin = dp(27);
        root.addView(greeting, greetingParams);

        TextClock clock = new TextClock(this);
        clock.setFormat24Hour("HH:mm");
        clock.setFormat12Hour("h:mm");
        clock.setTextColor(WHITE);
        clock.setTextSize(62);
        clock.setLetterSpacing(-0.045f);
        clock.setTypeface(Typeface.create("sans-serif-light", Typeface.NORMAL));
        LinearLayout.LayoutParams clockParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        clockParams.topMargin = dp(14);
        root.addView(clock, clockParams);

        TextClock date = new TextClock(this);
        date.setFormat24Hour("EEEE, d MMMM");
        date.setFormat12Hour("EEEE, d MMMM");
        date.setTextColor(MUTED);
        date.setTextSize(13);
        LinearLayout.LayoutParams dateParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        dateParams.topMargin = dp(1);
        root.addView(date, dateParams);

        LinearLayout featureCard = new LinearLayout(this);
        featureCard.setOrientation(LinearLayout.VERTICAL);
        featureCard.setPadding(dp(16), dp(13), dp(16), dp(13));
        featureCard.setBackground(new GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                new int[]{CARD_START, CARD_END}));
        TextView featureLabel = new TextView(this);
        featureLabel.setText("TU ESPACIO");
        featureLabel.setTextColor(ACCENT);
        featureLabel.setTextSize(9);
        featureLabel.setLetterSpacing(0.15f);
        featureCard.addView(featureLabel);
        TextView featureTitle = new TextView(this);
        featureTitle.setText("Todo en su sitio.");
        featureTitle.setTextColor(WHITE);
        featureTitle.setTextSize(14);
        featureTitle.setTypeface(Typeface.DEFAULT_BOLD);
        LinearLayout.LayoutParams featureTitleParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        featureTitleParams.topMargin = dp(5);
        featureCard.addView(featureTitle, featureTitleParams);
        TextView featureSubtitle = new TextView(this);
        featureSubtitle.setText("Un nuevo día. A tu manera.");
        featureSubtitle.setTextColor(SECONDARY_TEXT);
        featureSubtitle.setTextSize(10);
        LinearLayout.LayoutParams featureSubtitleParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        featureSubtitleParams.topMargin = dp(2);
        featureCard.addView(featureSubtitle, featureSubtitleParams);
        LinearLayout.LayoutParams cardParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        cardParams.topMargin = dp(20);
        root.addView(featureCard, cardParams);

        EditText search = new EditText(this);
        search.setSingleLine(true);
        search.setTextSize(13);
        search.setTextColor(WHITE);
        search.setHintTextColor(SEARCH_HINT);
        search.setHint("Buscar aplicaciones");
        search.setPadding(dp(15), 0, dp(15), 0);
        search.setBackground(roundRect(SEARCH_SURFACE, 14));
        search.setCompoundDrawablePadding(dp(8));
        search.setImeOptions(android.view.inputmethod.EditorInfo.IME_ACTION_SEARCH);
        LinearLayout.LayoutParams searchParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(48));
        searchParams.topMargin = dp(18);
        root.addView(search, searchParams);
        search.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int start, int count, int after) { }
            @Override public void onTextChanged(CharSequence s, int start, int before, int count) {
                renderApps(s == null ? "" : s.toString());
            }
            @Override public void afterTextChanged(Editable s) { }
        });

        TextView section = new TextView(this);
        section.setText("APLICACIONES");
        section.setTextColor(ACCENT);
        section.setTextSize(10);
        section.setLetterSpacing(0.15f);
        section.setTypeface(Typeface.DEFAULT_BOLD);
        LinearLayout.LayoutParams sectionParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        sectionParams.topMargin = dp(23);
        sectionParams.bottomMargin = dp(10);
        root.addView(section, sectionParams);

        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(false);
        scroll.setClipToPadding(false);
        appGrid = new GridLayout(this);
        appGrid.setColumnCount(isLowRamDevice() ? 3 : 4);
        appGrid.setUseDefaultMargins(false);
        scroll.addView(appGrid);
        root.addView(scroll, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f));

        TextView footer = new TextView(this);
        footer.setText("FIRST LIGHT  •  0.1.0");
        footer.setTextColor(FOOTER_TEXT);
        footer.setTextSize(9);
        footer.setGravity(Gravity.CENTER);
        footer.setLetterSpacing(0.13f);
        LinearLayout.LayoutParams footerParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(28));
        root.addView(footer, footerParams);
        return root;
    }

    private void loadInstalledApps() {
        Intent query = new Intent(Intent.ACTION_MAIN);
        query.addCategory(Intent.CATEGORY_LAUNCHER);
        installedApps.clear();

        List<ResolveInfo> resolved =
                getPackageManager().queryIntentActivities(query, 0);
        for (ResolveInfo info : resolved) {
            if (info == null || info.activityInfo == null) continue;
            String label = String.valueOf(info.loadLabel(getPackageManager()));
            installedApps.add(new LaunchableApp(info, label));
        }

        // Cache labels once per refresh. Search keystrokes should not repeatedly
        // ask PackageManager to resolve and localize every installed application.
        Collections.sort(installedApps, new Comparator<LaunchableApp>() {
            @Override
            public int compare(LaunchableApp first, LaunchableApp second) {
                return first.label.compareToIgnoreCase(second.label);
            }
        });
    }

    private void renderApps(String query) {
        if (appGrid == null) return;
        currentQuery = query == null ? "" : query;
        appGrid.removeAllViews();
        String normalized = currentQuery.trim().toLowerCase(Locale.ROOT);
        int shown = 0;

        for (final LaunchableApp app : installedApps) {
            final ResolveInfo resolved = app.resolveInfo;
            if (resolved.activityInfo.packageName.equals(getPackageName())) continue;
            if (!app.normalizedLabel.contains(normalized)) continue;

            LinearLayout tile = new LinearLayout(this);
            tile.setOrientation(LinearLayout.VERTICAL);
            tile.setGravity(Gravity.CENTER);
            tile.setPadding(dp(4), dp(10), dp(4), dp(11));
            tile.setBackground(roundRect(PANEL, 19));
            tile.setContentDescription(app.label);
            tile.setClickable(true);
            tile.setFocusable(true);

            ImageView icon = new ImageView(this);
            icon.setImageDrawable(resolved.loadIcon(getPackageManager()));
            icon.setScaleType(ImageView.ScaleType.FIT_CENTER);
            icon.setBackground(roundRect(ICON_SURFACE, 15));
            icon.setPadding(dp(8), dp(8), dp(8), dp(8));
            LinearLayout.LayoutParams iconParams = new LinearLayout.LayoutParams(dp(46), dp(46));
            tile.addView(icon, iconParams);

            TextView title = new TextView(this);
            title.setText(app.label);
            title.setTextColor(WHITE);
            title.setTextSize(10);
            title.setGravity(Gravity.CENTER);
            title.setMaxLines(1);
            title.setEllipsize(android.text.TextUtils.TruncateAt.END);
            LinearLayout.LayoutParams titleParams = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            titleParams.topMargin = dp(7);
            tile.addView(title, titleParams);

            tile.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View view) {
                    Intent launch = new Intent(Intent.ACTION_MAIN);
                    launch.addCategory(Intent.CATEGORY_LAUNCHER);
                    launch.setClassName(resolved.activityInfo.packageName, resolved.activityInfo.name);
                    launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    try {
                        startActivity(launch);
                    } catch (Exception ignored) {
                        // An app can disappear between enumeration and launch.
                        Toast.makeText(HomeActivity.this,
                                "No se pudo abrir esta aplicación.",
                                Toast.LENGTH_SHORT).show();
                    }
                }
            });

            GridLayout.LayoutParams params = new GridLayout.LayoutParams();
            params.width = 0;
            params.height = GridLayout.LayoutParams.WRAP_CONTENT;
            params.columnSpec = GridLayout.spec(GridLayout.UNDEFINED, 1f);
            params.setMargins(dp(4), dp(4), dp(4), dp(4));
            appGrid.addView(tile, params);
            shown++;
        }

        if (shown == 0) {
            TextView empty = new TextView(this);
            empty.setText(normalized.isEmpty()
                    ? "Tus aplicaciones aparecerán aquí"
                    : "No se han encontrado aplicaciones");
            empty.setTextColor(MUTED);
            empty.setTextSize(12);
            empty.setPadding(dp(8), dp(14), dp(8), dp(14));
            appGrid.addView(empty);
        }
    }

    private GradientDrawable roundRect(int color, int radiusDp) {
        GradientDrawable shape = new GradientDrawable();
        shape.setColor(color);
        shape.setCornerRadius(dp(radiusDp));
        shape.setStroke(dp(1), BORDER);
        return shape;
    }

    private int dp(float value) {
        return (int) (value * getResources().getDisplayMetrics().density + 0.5f);
    }
}
