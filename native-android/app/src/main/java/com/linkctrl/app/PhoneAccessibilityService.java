package com.linkctrl.app;

import android.accessibilityservice.AccessibilityService;
import android.accessibilityservice.GestureDescription;
import android.content.ComponentName;
import android.content.Context;
import android.graphics.Path;
import android.os.Build;
import android.provider.Settings;
import android.view.accessibility.AccessibilityEvent;
import android.view.accessibility.AccessibilityNodeInfo;

/**
 * Injects touch gestures and system actions from the local LINKCTRL control channel.
 * Must be enabled by the owner in Android Accessibility settings.
 */
public class PhoneAccessibilityService extends AccessibilityService {
    private static volatile PhoneAccessibilityService instance;
    public static PhoneAccessibilityService getInstance() { return instance; }

    public static boolean isEnabled(Context ctx) {
        try {
            String s = Settings.Secure.getString(ctx.getContentResolver(), Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES);
            if (s == null) return false;
            String flat = new ComponentName(ctx, PhoneAccessibilityService.class).flattenToString();
            for (String part : s.split(":")) {
                if (part.trim().equals(flat) || part.trim().startsWith(flat + "/")) return true;
                if (part.trim().contains("com.linkctrl.app/" + PhoneAccessibilityService.class.getSimpleName())) return true;
            }
            return false;
        } catch (Exception e) { return false; }
    }

    @Override public void onServiceConnected() { instance = this; }
    @Override public void onDestroy() { instance = null; super.onDestroy(); }
    @Override public void onAccessibilityEvent(AccessibilityEvent event) {}
    @Override public void onInterrupt() {}

    public boolean tap(float x, float y) {
        if (Build.VERSION.SDK_INT < 24) return false;
        Path p = new Path();
        p.moveTo(x, y);
        GestureDescription.StrokeDescription sd = new GestureDescription.StrokeDescription(p, 0, 80);
        GestureDescription gd = new GestureDescription.Builder().addStroke(sd).build();
        return dispatchGesture(gd, null, null);
    }

    public boolean swipe(float x1, float y1, float x2, float y2, long duration) {
        if (Build.VERSION.SDK_INT < 24) return false;
        long d = Math.max(120, Math.min(1400, duration));
        Path p = new Path();
        p.moveTo(x1, y1);
        p.lineTo(x2, y2);
        GestureDescription.StrokeDescription sd = new GestureDescription.StrokeDescription(p, 0, d);
        GestureDescription gd = new GestureDescription.Builder().addStroke(sd).build();
        return dispatchGesture(gd, null, null);
    }

    public boolean gesturePath(float[] xs, float[] ys, long duration) {
        if (Build.VERSION.SDK_INT < 24 || xs == null || xs.length < 2) return tap(xs != null && xs.length > 0 ? xs[0] : 0, ys != null && ys.length > 0 ? ys[0] : 0);
        Path p = new Path();
        p.moveTo(xs[0], ys[0]);
        for (int i = 1; i < xs.length; i++) p.lineTo(xs[i], ys[i]);
        long d = Math.max(120, Math.min(2000, duration));
        GestureDescription gd = new GestureDescription.Builder()
                .addStroke(new GestureDescription.StrokeDescription(p, 0, d)).build();
        return dispatchGesture(gd, null, null);
    }

    public boolean key(String key) {
        if (key == null) return false;
        switch (key.toLowerCase()) {
            case "back": return performGlobalAction(GLOBAL_ACTION_BACK);
            case "home": return performGlobalAction(GLOBAL_ACTION_HOME);
            case "recents": case "recent": return performGlobalAction(GLOBAL_ACTION_RECENTS);
            case "notifications": return performGlobalAction(GLOBAL_ACTION_NOTIFICATIONS);
            case "quick_settings": case "settings": return performGlobalAction(GLOBAL_ACTION_QUICK_SETTINGS);
            case "power": case "lock":
                if (Build.VERSION.SDK_INT >= 28) return performGlobalAction(GLOBAL_ACTION_LOCK_SCREEN);
                return false;
            default: return false;
        }
    }

    public boolean typeText(String text) {
        if (text == null || text.isEmpty()) return false;
        AccessibilityNodeInfo root = getRootInActiveWindow();
        if (root == null) return false;
        AccessibilityNodeInfo focused = root.findFocus(AccessibilityNodeInfo.FOCUS_INPUT);
        if (focused == null) return false;
        android.os.Bundle args = new android.os.Bundle();
        args.putCharSequence(AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE, text);
        boolean ok = focused.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args);
        try { focused.recycle(); } catch (Exception ignored) {}
        return ok;
    }
}
