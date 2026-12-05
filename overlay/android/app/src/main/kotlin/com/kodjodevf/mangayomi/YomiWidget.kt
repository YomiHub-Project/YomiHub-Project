package com.kodjodevf.mangayomi

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray

/**
 * YomiHub 0.6.8 (YomiHub Update: "Widget Project") – home-screen widget
 * "Tiếp tục đọc / xem": the 3 most recent titles of the in-app history
 * (title + "Chương/Tập …" + Truyện/Phim/Tiểu thuyết). Plain RemoteViews,
 * no extra library, works from API 23 (Android 6 APK) upward.
 *
 * The Flutter side pushes a small JSON snapshot through the
 * "com.yomihub/tools" channel ("updateWidget") when the app goes to the
 * background; tapping a row (or the header) opens YomiHub.
 */
class YomiWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, build(context))
    }

    companion object {
        private const val PREFS = "yomihub_widget"
        private const val KEY = "items"
        private val rowIds = intArrayOf(R.id.yh_w_row0, R.id.yh_w_row1, R.id.yh_w_row2)
        private val titleIds = intArrayOf(R.id.yh_w_title0, R.id.yh_w_title1, R.id.yh_w_title2)
        private val subIds = intArrayOf(R.id.yh_w_sub0, R.id.yh_w_sub1, R.id.yh_w_sub2)

        /** Saves the snapshot (JSON array of {title, sub}) and redraws every widget. */
        fun save(context: Context, json: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, json).apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, YomiWidget::class.java))
            for (id in ids) manager.updateAppWidget(id, build(context))
        }

        fun count(context: Context): Int =
            AppWidgetManager.getInstance(context)
                .getAppWidgetIds(ComponentName(context, YomiWidget::class.java)).size

        private fun build(context: Context): RemoteViews {
            val v = RemoteViews(context.packageName, R.layout.yomi_widget)
            val open = context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(context, MainActivity::class.java)
            open.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            var flags = PendingIntent.FLAG_UPDATE_CURRENT
            if (Build.VERSION.SDK_INT >= 23) flags = flags or PendingIntent.FLAG_IMMUTABLE
            val pi = PendingIntent.getActivity(context, 0, open, flags)
            v.setOnClickPendingIntent(R.id.yh_w_root, pi)
            val items = try {
                JSONArray(context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, "[]"))
            } catch (e: Exception) {
                JSONArray()
            }
            v.setViewVisibility(R.id.yh_w_empty, if (items.length() == 0) View.VISIBLE else View.GONE)
            for (i in rowIds.indices) {
                if (i < items.length()) {
                    val o = items.optJSONObject(i)
                    v.setViewVisibility(rowIds[i], View.VISIBLE)
                    v.setTextViewText(titleIds[i], o?.optString("title") ?: "")
                    v.setTextViewText(subIds[i], o?.optString("sub") ?: "")
                    v.setOnClickPendingIntent(rowIds[i], pi)
                } else {
                    v.setViewVisibility(rowIds[i], View.GONE)
                }
            }
            return v
        }
    }
}
