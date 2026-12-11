package com.lyro.home;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.ResolveInfo;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.GridLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextClock;
import android.widget.TextView;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;

public final class HomeActivity extends Activity {
    private static final int BG = Color.rgb(12, 13, 24);
    private static final int PANEL = Color.rgb(25, 27, 45);
    private static final int MUTED = Color.rgb(166, 169, 190);
    private static final int ACCENT = Color.rgb(183, 168, 255);

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(BG);
        getWindow().setNavigationBarColor(BG);
        getWindow().getDecorView().setSystemUiVisibility(0);
        setContentView(buildHome());
    }

    private View buildHome() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(24), dp(28), dp(24), dp(16));
        root.setBackground(new GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                new int[]{Color.rgb(26, 25, 48), BG, Color.rgb(10, 17, 30)}));

        TextView wordmark = new TextView(this);
        wordmark.setText("LYRO");
        wordmark.setTextColor(Color.WHITE);
        wordmark.setTextSize(15);
        wordmark.setLetterSpacing(0.24f);
        wordmark.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        root.addView(wordmark);

        TextClock clock = new TextClock(this);
        clock.setFormat24Hour("HH:mm");
        clock.setFormat12Hour("h:mm");
        clock.setTextColor(Color.WHITE);
        clock.setTextSize(58);
        clock.setTypeface(Typeface.create("sans-serif-light", Typeface.NORMAL));
        LinearLayout.LayoutParams clockParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        clockParams.topMargin = dp(38);
        root.addView(clock, clockParams);

        TextClock date = new TextClock(this);
        date.setFormat24Hour("EEEE, d MMMM");
        date.setFormat12Hour("EEEE, d MMMM");
        date.setTextColor(MUTED);
        date.setTextSize(15);
        root.addView(date);

        TextView section = new TextView(this);
        section.setText("TUS APLICACIONES");
        section.setTextColor(ACCENT);
        section.setTextSize(11);
        section.setLetterSpacing(0.14f);
        section.setTypeface(Typeface.DEFAULT_BOLD);
        LinearLayout.LayoutParams sectionParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        sectionParams.topMargin = dp(42);
        sectionParams.bottomMargin = dp(14);
        root.addView(section, sectionParams);

        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(false);
        GridLayout grid = new GridLayout(this);
        grid.setColumnCount(4);
        grid.setUseDefaultMargins(false);
        populateApps(grid);
        scroll.addView(grid);
        root.addView(scroll, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f));

        TextView footer = new TextView(this);
        footer.setText("LYRO OS  •  FIRST LIGHT");
        footer.setTextColor(Color.rgb(105, 108, 132));
        footer.setTextSize(10);
        footer.setGravity(Gravity.CENTER);
        footer.setLetterSpacing(0.12f);
        LinearLayout.LayoutParams footerParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(36));
        root.addView(footer, footerParams);
        return root;
    }

    private void populateApps(GridLayout grid) {
        Intent query = new Intent(Intent.ACTION_MAIN);
        query.addCategory(Intent.CATEGORY_LAUNCHER);
        List<ResolveInfo> apps = new ArrayList<>(
                getPackageManager().queryIntentActivities(query, 0));
        Collections.sort(apps, new Comparator<ResolveInfo>() {
            @Override
            public int compare(ResolveInfo a, ResolveInfo b) {
                return String.valueOf(a.loadLabel(getPackageManager())).compareToIgnoreCase(
                        String.valueOf(b.loadLabel(getPackageManager())));
            }
        });

        for (final ResolveInfo app : apps) {
            if (app.activityInfo.packageName.equals(getPackageName())) continue;
            LinearLayout tile = new LinearLayout(this);
            tile.setOrientation(LinearLayout.VERTICAL);
            tile.setGravity(Gravity.CENTER);
            tile.setPadding(dp(4), dp(10), dp(4), dp(12));
            tile.setBackground(roundRect(PANEL, 22));

            ImageView icon = new ImageView(this);
            icon.setImageDrawable(app.loadIcon(getPackageManager()));
            LinearLayout.LayoutParams iconParams = new LinearLayout.LayoutParams(dp(42), dp(42));
            tile.addView(icon, iconParams);

            TextView label = new TextView(this);
            label.setText(app.loadLabel(getPackageManager()));
            label.setTextColor(Color.WHITE);
            label.setTextSize(11);
            label.setGravity(Gravity.CENTER);
            label.setMaxLines(1);
            LinearLayout.LayoutParams labelParams = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            labelParams.topMargin = dp(7);
            tile.addView(label, labelParams);

            tile.setContentDescription(app.loadLabel(getPackageManager()));
            tile.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View view) {
                    Intent launch = new Intent(Intent.ACTION_MAIN);
                    launch.addCategory(Intent.CATEGORY_LAUNCHER);
                    launch.setClassName(app.activityInfo.packageName, app.activityInfo.name);
                    launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    try {
                        startActivity(launch);
                    } catch (Exception ignored) {
                        // An app can disappear between enumeration and launch.
                    }
                }
            });

            GridLayout.LayoutParams params = new GridLayout.LayoutParams();
            params.width = 0;
            params.height = GridLayout.LayoutParams.WRAP_CONTENT;
            params.columnSpec = GridLayout.spec(GridLayout.UNDEFINED, 1f);
            params.setMargins(dp(4), dp(4), dp(4), dp(4));
            grid.addView(tile, params);
        }

        if (apps.isEmpty()) {
            TextView empty = new TextView(this);
            empty.setText("Tus aplicaciones aparecerán aquí");
            empty.setTextColor(MUTED);
            empty.setTextSize(14);
            grid.addView(empty);
        }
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
