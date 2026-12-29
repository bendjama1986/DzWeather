package com.algeria.weather

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import kotlin.concurrent.thread

private fun shortMessage(r: Report): String = when {
    r.code in 71..77 || r.code == 85 || r.code == 86 -> "رد بالك تزلق ❄️"
    r.code >= 51 -> "ادّي " + listOf("السيوانة", "المّارية").random() + " ☂️"
    r.temp >= 35 -> "اشرب الما 💧"
    r.temp <= 10 -> "لبّس مليح 🧣"
    r.code >= 2 -> "الجو مسحّب ☁️"
    else -> "جو شباب 🌿"
}

class WeatherWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val pending = goAsync()
        thread {
            try { draw(context, manager, ids) } finally { pending.finish() }
        }
    }

    companion object {
        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, WeatherWidgetProvider::class.java))
            if (ids.isNotEmpty()) thread { draw(context, manager, ids) }
        }

        private fun draw(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val city = savedCity(context)
            val report = runCatching { fetch(city) }.getOrNull()
            val views = RemoteViews(context.packageName, R.layout.widget_weather)
            views.setTextViewText(R.id.widget_wilaya, city.name + (report?.let { " · " + describe(it.code).second } ?: ""))
            views.setTextViewText(R.id.widget_temp, report?.let { "${describe(it.code).first} ${it.temp}°" } ?: "--°")
            views.setTextViewText(R.id.widget_msg, report?.let { shortMessage(it) } ?: "ما كاش أنترنت")
            val open = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, open)
            manager.updateAppWidget(ids, views)
        }
    }
}
