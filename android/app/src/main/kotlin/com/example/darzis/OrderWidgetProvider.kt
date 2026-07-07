package com.example.darzis

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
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
                        val openAppIntent =
                            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                        setOnClickPendingIntent(R.id.widget_container, openAppIntent)

                        val quickAddIntent = HomeWidgetLaunchIntent.getActivity(
                            context,
                            MainActivity::class.java,
                            Uri.parse("darzis://quick-add"),
                        )
                        setOnClickPendingIntent(R.id.widget_quick_add, quickAddIntent)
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

    companion object {
        private const val TAG = "OrderWidgetProvider"
        const val KEY_CUTTING = "cutting_count"
        const val KEY_STITCHING = "stitching_count"
        const val KEY_READY = "ready_count"
        const val KEY_TOTAL = "total_count"
    }
}
