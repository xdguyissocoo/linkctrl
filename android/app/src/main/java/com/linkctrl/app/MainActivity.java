package com.linkctrl.app;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import androidx.annotation.Nullable;
import android.content.Intent;
import android.os.Build;

public class MainActivity extends FlutterActivity {
    private static final CHANNEL = "linkctrl/native";

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        
        new MethodChannel(flutterEngine.getFlutterMessenger(), CHANNEL)
            .setMethodCallHandler(
                (MethodCall methodCall, @Nullable Result result) -> {
                    // Handle native method calls from Flutter
                    String method = methodCall.method;
                    
                    if ("getPlatformVersion".equals(method)) {
                        result.success("Android " + Build.VERSION.SDK_INT);
                    } else if ("startPairing".equals(method)) {
                        // Trigger pairing code generation
                        // This will be handled by the Flutter pairing service
                        result.success("Pairing started");
                    } else if ("disconnect".equals(method)) {
                        // Disconnect remote session
                        result.success("Disconnected");
                    } else {
                        result.notImplemented();
                    }
                }
            );
    }
}