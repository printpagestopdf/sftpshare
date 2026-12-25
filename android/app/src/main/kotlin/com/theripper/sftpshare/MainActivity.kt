package com.theripper.sftpshare

import io.flutter.embedding.android.FlutterActivity
import android.os.Bundle
import android.graphics.Color
import android.view.View

import android.content.Intent
import android.net.Uri
import io.flutter.plugin.common.MethodChannel

import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import java.io.ByteArrayOutputStream

class MainActivity: FlutterActivity() {
    private var callingAppName: String? = null

    override fun getInitialRoute(): String {
        return "/settings"  // Startseite für "normales" Öffnen
    }


    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
/*
        val pm = applicationContext.packageManager
        val fromPackage: String? = when {
            intent.getParcelableExtra<Uri>(Intent.EXTRA_REFERRER) != null -> {
                intent.getParcelableExtra<Uri>(Intent.EXTRA_REFERRER)?.host
            }
            callingActivity != null -> callingActivity?.packageName
            callingPackage != null -> callingPackage
            getReferrer() != null -> getReferrer()?.host
            else -> null
        }

        var callingAppName: String? = null
        if (fromPackage != null) {
            try {
                val appInfo = pm.getApplicationInfo(fromPackage, 0)
                callingAppName = pm.getApplicationLabel(appInfo).toString()
            } catch (e: Exception) {
                callingAppName = fromPackage // fallback
            }
        }

        // Channel für Flutter
        flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
            MethodChannel(messenger, "share.receiver.channel")
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "currentActivity" -> result.success("MainActivity")
                        "getCallerApp" -> result.success(callingAppName)
                        else -> result.notImplemented()
                    }
                }
        }
        */
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mime_icon")
            .setMethodCallHandler { call, result ->
                val mime = call.arguments as? String
                if (call.method != "get" || mime == null || Build.VERSION.SDK_INT < 29) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                val d = contentResolver.getTypeInfo(mime).icon.loadDrawable(this)
                if (d == null) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                val bmp = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888)
                d.setBounds(0, 0, 96, 96)
                d.draw(Canvas(bmp))
                val out = ByteArrayOutputStream()
                bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
                result.success(out.toByteArray())
            }
    }    
}
