package com.example.darzis

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class OrderWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val cutting = widgetData.getInt(KEY_CUTTING, 0)
        val stitching = widgetData.getInt(KEY_STITCHING, 0)
        val ready = widgetData.getInt(KEY_READY, 0)
        val total = widgetData.getInt(KEY_TOTAL, 0)

        appWidgetIds.forEach { widgetId ->
            try {
                val views = RemoteViews(context.packageName, R.layout.widget_layout).apply {
                    setTextViewText(R.id.widget_cutting_count, cutting.toString())
                    setTextViewText(R.id.widget_stitching_count, stitching.toString())
                    setTextViewText(R.id.widget_ready_count, ready.toString())
                    setTextViewText(R.id.widget_total_count, total.toString())

                    try {
                        setOnClickPendingIntent(
                            R.id.widget_container,
                            widgetLaunchIntent(context, REQUEST_OPEN_APP),
                        )

                        setOnClickPendingIntent(
                            R.id.widget_quick_add,
                            widgetLaunchIntent(context, REQUEST_QUICK_ADD, ACTION_QUICK_ADD),
                        )

                        setOnClickPendingIntent(
                            R.id.widget_btn_export,
                            widgetLaunchIntent(context, REQUEST_EXPORT, ACTION_BACKUP_DIALOG),
                        )

                        setOnClickPendingIntent(
                            R.id.widget_btn_import,
                            widgetLaunchIntent(context, REQUEST_IMPORT, ACTION_IMPORT_FLOW),
                        )
                    } catch (e: Exception) {
                        Log.w(TAG, "Widget click intents skipped", e)
                    }
                }

                appWidgetManager.updateAppWidget(widgetId, views)
            } catch (e: Exception) {
                Log.e(TAG, "Failed to update widget $widgetId", e)
            }
        }
    }

    private fun widgetLaunchIntent(
        context: Context,
        requestCode: Int,
        widgetAction: String? = null,
    ): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
            if (widgetAction != null) {
                putExtra(EXTRA_WIDGET_ACTION, widgetAction)
            }
        }

        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }

        return PendingIntent.getActivity(context, requestCode, intent, flags)
    }

    companion object {
        private const val TAG = "OrderWidgetProvider"

        const val EXTRA_WIDGET_ACTION = "widget_action"
        const val ACTION_QUICK_ADD = "quick_add"
        const val ACTION_BACKUP_DIALOG = "backup_dialog"
        const val ACTION_IMPORT_FLOW = "import_flow"

        private const val REQUEST_OPEN_APP = 1
        private const val REQUEST_QUICK_ADD = 2
        private const val REQUEST_EXPORT = 3
        private const val REQUEST_IMPORT = 4

        const val KEY_CUTTING = "cutting_count"
        const val KEY_STITCHING = "stitching_count"
        const val KEY_READY = "ready_count"
        const val KEY_TOTAL = "total_count"
    }
}
