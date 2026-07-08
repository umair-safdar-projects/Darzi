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
                            widgetLaunchIntent(context, REQUEST_QUICK_ADD),
                        )

                        setOnClickPendingIntent(
                            R.id.widget_btn_export,
                            widgetLaunchIntent(context, REQUEST_EXPORT),
                        )

                        setOnClickPendingIntent(
                            R.id.widget_btn_import,
                            widgetLaunchIntent(context, REQUEST_IMPORT),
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

    private fun widgetLaunchIntent(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
        }

        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }

        return PendingIntent.getActivity(context, requestCode, intent, flags)
    }

    companion object {
        private const val TAG = "OrderWidgetProvider"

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
