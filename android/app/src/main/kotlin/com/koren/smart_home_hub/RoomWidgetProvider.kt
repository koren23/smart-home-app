package com.koren.smart_home_hub

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray

/**
 * Home-screen widget: shows one room's devices (up to 4); ‹ › cycle rooms.
 * Room data comes from Flutter (lib/widget_sync.dart) via home_widget prefs.
 */
class RoomWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) render(context, manager, id)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val delta = when (intent.action) {
            ACTION_PREV -> -1
            ACTION_NEXT -> 1
            else -> return
        }
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, -1)
        if (id == -1) return
        val count = pages(loadRooms(context)).size.coerceAtLeast(1)
        val prefs = state(context)
        val next = Math.floorMod(prefs.getInt(key(id), 0) + delta, count)
        prefs.edit().putInt(key(id), next).apply()
        render(context, AppWidgetManager.getInstance(context), id)
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        val edit = state(context).edit()
        for (id in ids) edit.remove(key(id))
        edit.apply()
    }

    private fun render(context: Context, manager: AppWidgetManager, id: Int) {
        val views = RemoteViews(context.packageName, R.layout.room_widget)
        val rooms = loadRooms(context)

        // Tapping anywhere that isn't an arrow or a device (header, gaps, background) opens the app.
        views.setOnClickPendingIntent(R.id.widget_root, openSelf(context, id * 10 + 9))
        views.setOnClickPendingIntent(R.id.btn_prev, navIntent(context, id, ACTION_PREV))
        views.setOnClickPendingIntent(R.id.btn_next, navIntent(context, id, ACTION_NEXT))

        val pages = pages(rooms)
        if (pages.isEmpty()) {
            views.setTextViewText(R.id.empty_text, "Open Smart Home once to set up the widget")
            views.setViewVisibility(R.id.grid, View.GONE)
            views.setViewVisibility(R.id.empty_text, View.VISIBLE)
            manager.updateAppWidget(id, views)
            return
        }

        val index = Math.floorMod(state(context).getInt(key(id), 0), pages.size)
        val page = pages[index]
        val room = rooms.getJSONObject(page.room)
        val accent = room.getLong("accent").toInt()

        val title = room.getString("name").uppercase()
        views.setTextViewText(
            R.id.room_name,
            if (page.count > 1) "$title · ${page.page + 1}/${page.count}" else title,
        )
        views.setTextColor(R.id.room_name, accent)
        views.setTextViewText(
            R.id.room_dots,
            (0 until rooms.length()).joinToString(" ") { if (it == page.room) "●" else "○" },
        )

        val all = room.getJSONArray("devices")
        if (all.length() == 0) {
            views.setTextViewText(R.id.empty_text, "No devices in this room")
            views.setViewVisibility(R.id.grid, View.GONE)
            views.setViewVisibility(R.id.empty_text, View.VISIBLE)
            manager.updateAppWidget(id, views)
            return
        }
        views.setViewVisibility(R.id.grid, View.VISIBLE)
        views.setViewVisibility(R.id.empty_text, View.GONE)

        val start = page.page * PER_PAGE
        for (i in 0 until PER_PAGE) {
            if (start + i >= all.length()) {
                views.setViewVisibility(CELLS[i], View.INVISIBLE)
                continue
            }
            val d = all.getJSONObject(start + i)
            views.setViewVisibility(CELLS[i], View.VISIBLE)
            views.setTextViewText(NAMES[i], d.getString("name"))
            views.setImageViewResource(ICONS[i], iconFor(d.getString("icon")))
            views.setInt(ICONS[i], "setColorFilter", accent)

            val pkg = if (d.isNull("package")) null else d.getString("package")
            val launch = pkg?.let { context.packageManager.getLaunchIntentForPackage(it) }
            val requestCode = id * 10 + i
            val pi = if (launch != null) {
                launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                PendingIntent.getActivity(context, requestCode, launch, FLAGS)
            } else {
                openSelf(context, requestCode) // not linked → open app to link it
            }
            views.setOnClickPendingIntent(CELLS[i], pi)
        }
        manager.updateAppWidget(id, views)
    }

    /** One entry per widget "page": rooms with >4 devices span several pages. */
    private data class Page(val room: Int, val page: Int, val count: Int)

    private fun pages(rooms: JSONArray): List<Page> {
        val out = mutableListOf<Page>()
        for (r in 0 until rooms.length()) {
            val n = rooms.getJSONObject(r).getJSONArray("devices").length()
            val count = maxOf(1, (n + PER_PAGE - 1) / PER_PAGE)
            for (p in 0 until count) out.add(Page(r, p, count))
        }
        return out
    }

    private fun navIntent(context: Context, id: Int, action: String): PendingIntent {
        val intent = Intent(context, RoomWidgetProvider::class.java).apply {
            this.action = action
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
        }
        val code = id * 10 + if (action == ACTION_PREV) 7 else 8
        return PendingIntent.getBroadcast(context, code, intent, FLAGS)
    }

    private fun openSelf(context: Context, code: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return PendingIntent.getActivity(context, code, intent, FLAGS)
    }

    private fun loadRooms(context: Context): JSONArray = try {
        JSONArray(HomeWidgetPlugin.getData(context).getString("rooms", "[]") ?: "[]")
    } catch (e: Exception) {
        JSONArray()
    }

    private fun state(context: Context) =
        context.getSharedPreferences("room_widget_state", Context.MODE_PRIVATE)

    private fun key(id: Int) = "room_$id"

    private fun iconFor(name: String) = when (name) {
        "ac" -> R.drawable.wi_ac
        "tv" -> R.drawable.wi_tv
        "cast" -> R.drawable.wi_cast
        "bulb" -> R.drawable.wi_bulb
        "firetv" -> R.drawable.wi_firetv
        "remote" -> R.drawable.wi_remote
        "gate" -> R.drawable.wi_gate
        "water" -> R.drawable.wi_water
        "vacuum" -> R.drawable.wi_vacuum
        "headphones" -> R.drawable.wi_headphones
        "pc" -> R.drawable.wi_pc
        "speaker" -> R.drawable.wi_speaker
        "fan" -> R.drawable.wi_fan
        "camera" -> R.drawable.wi_camera
        "lock" -> R.drawable.wi_lock
        "plug" -> R.drawable.wi_plug
        else -> R.drawable.wi_remote
    }

    companion object {
        private const val ACTION_PREV = "com.koren.smart_home_hub.ROOM_PREV"
        private const val ACTION_NEXT = "com.koren.smart_home_hub.ROOM_NEXT"
        private const val PER_PAGE = 4
        private const val FLAGS = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        private val CELLS = intArrayOf(R.id.cell0, R.id.cell1, R.id.cell2, R.id.cell3)
        private val ICONS = intArrayOf(R.id.icon0, R.id.icon1, R.id.icon2, R.id.icon3)
        private val NAMES = intArrayOf(R.id.name0, R.id.name1, R.id.name2, R.id.name3)

    }
}
