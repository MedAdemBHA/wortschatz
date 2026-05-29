package com.example.wortschatz

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin

class WortschatzWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.wortschatz_widget)

            try {
                val prefs = HomeWidgetPlugin.getData(context)
                val streak = prefs.getInt("streak", 0)
                val due = prefs.getInt("due", 0)
                views.setTextViewText(R.id.widget_streak_value, "🔥 $streak")
                views.setTextViewText(R.id.widget_due_value, due.toString())
            } catch (_: Throwable) {
                views.setTextViewText(R.id.widget_streak_value, "🔥 0")
                views.setTextViewText(R.id.widget_due_value, "0")
            }

            views.setOnClickPendingIntent(
                R.id.widget_btn_review,
                buildLaunchIntent(context, "wortschatzwidget://review", 101)
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_add,
                buildLaunchIntent(context, "wortschatzwidget://add", 102)
            )
            views.setOnClickPendingIntent(
                R.id.widget_due_value,
                buildLaunchIntent(context, "wortschatzwidget://review", 103)
            )

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun buildLaunchIntent(
        context: Context,
        uri: String,
        requestCode: Int
    ): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
            data = Uri.parse(uri)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }
        return PendingIntent.getActivity(context, requestCode, intent, flags)
    }
}
