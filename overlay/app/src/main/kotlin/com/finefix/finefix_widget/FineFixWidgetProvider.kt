package com.finefix.finefix_widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class FineFixWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (id in appWidgetIds) {
            val v = RemoteViews(context.packageName, R.layout.finefix_widget)

            fun s(key: String, def: String): String = widgetData.getString(key, def) ?: def

            fun go(viewId: Int, path: String) {
                val pi = HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java, Uri.parse("finefix://tab/$path")
                )
                v.setOnClickPendingIntent(viewId, pi)
            }

            v.setTextViewText(R.id.w_degree, s("degree", "Mechanical Engineering"))
            v.setTextViewText(R.id.w_date1, s("date1", ""))
            v.setTextViewText(R.id.w_date2, s("date2", ""))

            val dots = intArrayOf(R.id.w_dot1, R.id.w_dot2, R.id.w_dot3, R.id.w_dot4)
            val lines = intArrayOf(R.id.w_d1, R.id.w_d2, R.id.w_d3, R.id.w_d4)
            for (i in 0..3) {
                var t = s("d${i + 1}", "")
                if (t.isEmpty() && i == 0) t = "Nothing planned today"
                v.setTextViewText(lines[i], t)
                v.setViewVisibility(dots[i], if (t.isEmpty()) View.INVISIBLE else View.VISIBLE)
                try {
                    v.setInt(dots[i], "setColorFilter", Color.parseColor(s("c${i + 1}", "#FF8A00")))
                } catch (e: Exception) {
                }
            }

            v.setTextViewText(R.id.w_next_name, s("next_name", "No class"))
            val nextMs = s("next_ms", "0").toLongOrNull() ?: 0L
            val now = System.currentTimeMillis()
            if (nextMs > now) {
                val base = SystemClock.elapsedRealtime() + (nextMs - now)
                if (Build.VERSION.SDK_INT >= 24) v.setChronometerCountDown(R.id.w_timer, true)
                v.setChronometer(R.id.w_timer, base, null, true)
                v.setViewVisibility(R.id.w_timer, View.VISIBLE)
                v.setViewVisibility(R.id.w_timer_off, View.GONE)
            } else {
                v.setViewVisibility(R.id.w_timer, View.GONE)
                v.setViewVisibility(R.id.w_timer_off, View.VISIBLE)
            }

            v.setTextViewText(R.id.w_q_sub, s("q_sub", "0"))
            v.setTextViewText(R.id.w_q_asg, s("q_asg", "0"))
            v.setTextViewText(R.id.w_q_exm, s("q_exm", "0"))

            val prog = s("progress", "0").toIntOrNull() ?: 0
            v.setProgressBar(R.id.w_ring, 100, prog, false)
            v.setTextViewText(R.id.w_ring_text, "$prog%")

            go(R.id.w_root, "diary")
            go(R.id.w_nav_diary, "diary")
            go(R.id.w_nav_timetable, "timetable")
            go(R.id.w_nav_syllabus, "syllabus")
            go(R.id.w_nav_tasks, "tasks")
            go(R.id.w_viewall, "diary")
            go(R.id.w_add_note, "addnote")
            go(R.id.w_next_card, "timetable")
            go(R.id.w_b_notes, "diary")
            go(R.id.w_b_time, "timetable")
            go(R.id.w_b_syl, "syllabus")
            go(R.id.w_b_set, "settings")

            appWidgetManager.updateAppWidget(id, v)
        }
    }
}

