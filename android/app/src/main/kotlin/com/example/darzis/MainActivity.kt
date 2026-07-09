package com.example.darzis

import android.content.Intent
import androidx.core.content.FileProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WIDGET_ACTION_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getLaunchWidgetAction" -> {
                    val action = readWidgetAction(intent)
                    clearWidgetAction(intent)
                    result.success(action)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WHATSAPP_SHARE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "shareImageToWhatsApp" -> {
                    val filePath = call.argument<String>("filePath")
                    val phone = call.argument<String>("phone")
                    val caption = call.argument<String>("caption") ?: ""
                    if (filePath.isNullOrBlank() || phone.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "filePath and phone are required", null)
                        return@setMethodCallHandler
                    }
                    shareImageToWhatsApp(filePath, phone, caption, result)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    private fun shareImageToWhatsApp(
        filePath: String,
        phone: String,
        caption: String,
        result: MethodChannel.Result,
    ) {
        try {
            val file = File(filePath)
            if (!file.exists()) {
                result.error("FILE_NOT_FOUND", "Image file not found", null)
                return
            }

            val digits = phone.replace(Regex("[^0-9]"), "")
            var formatted = digits
            when {
                formatted.startsWith("92") -> Unit
                formatted.startsWith("0") && formatted.length >= 10 ->
                    formatted = "92${formatted.substring(1)}"
                formatted.isNotEmpty() -> formatted = "92$formatted"
            }

            if (formatted.length < 11) {
                result.error("INVALID_PHONE", "Invalid phone number", null)
                return
            }

            val jid = "${formatted}@s.whatsapp.net"
            val authority = "${applicationContext.packageName}.fileprovider"
            val uri = FileProvider.getUriForFile(this, authority, file)

            val packages = listOf("com.whatsapp", "com.whatsapp.w4b")
            for (pkg in packages) {
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "image/png"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    if (caption.isNotBlank()) {
                        putExtra(Intent.EXTRA_TEXT, caption)
                    }
                    putExtra("jid", jid)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    setPackage(pkg)
                }

                if (intent.resolveActivity(packageManager) != null) {
                    grantUriPermission(pkg, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    startActivity(intent)
                    result.success(true)
                    return
                }
            }

            result.error("WHATSAPP_NOT_FOUND", "WhatsApp not installed", null)
        } catch (e: Exception) {
            result.error("SHARE_FAILED", e.message, null)
        }
    }

    private fun readWidgetAction(launchIntent: Intent?): String? {
        if (launchIntent?.action != HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION) {
            return null
        }
        return launchIntent.getStringExtra(OrderWidgetProvider.EXTRA_WIDGET_ACTION)
    }

    private fun clearWidgetAction(launchIntent: Intent?) {
        launchIntent?.removeExtra(OrderWidgetProvider.EXTRA_WIDGET_ACTION)
    }

    companion object {
        const val WIDGET_ACTION_CHANNEL = "darzis/widget_action"
        const val WHATSAPP_SHARE_CHANNEL = "darzis/whatsapp_share"
    }
}
