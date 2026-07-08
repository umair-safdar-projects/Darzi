package com.example.darzis

import android.content.Intent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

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
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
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
    }
}
