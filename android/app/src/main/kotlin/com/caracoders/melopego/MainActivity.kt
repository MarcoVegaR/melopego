package com.caracoders.melopego

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "melopego/sharing")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareText" -> {
                        val text = call.arguments as? String
                        if (text.isNullOrBlank()) {
                            result.error("empty_text", null, null)
                            return@setMethodCallHandler
                        }
                        val share = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        try {
                            startActivity(Intent.createChooser(share, null))
                            result.success(null)
                        } catch (_: ActivityNotFoundException) {
                            result.error("share_unavailable", null, null)
                        }
                    }
                    "showsClipboardPreview" ->
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)
                    "openLocation" -> {
                        val uri = (call.arguments as? String)?.let(Uri::parse)
                        if (uri == null || uri.scheme?.lowercase() !in listOf("http", "https") ||
                            uri.host.isNullOrBlank()
                        ) {
                            result.error("invalid_location", null, null)
                            return@setMethodCallHandler
                        }
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW, uri.normalizeScheme()))
                            result.success(null)
                        } catch (_: ActivityNotFoundException) {
                            result.error("location_unavailable", null, null)
                        } catch (_: SecurityException) {
                            result.error("location_unavailable", null, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
