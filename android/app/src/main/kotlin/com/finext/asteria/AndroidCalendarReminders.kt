package com.finext.asteria

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.util.AtomicFile
import android.util.Log
import org.json.JSONObject
import java.io.File
import java.io.FileNotFoundException
import java.util.Calendar

internal data class AndroidReminder(
    val id: String,
    val title: String,
    val body: String,
    val triggerAt: Long,
    val dailyMinutes: Int?,
)

internal class AndroidCalendarReminders(private val context: Context) {
    companion object {
        const val DELIVERY_ACTION = "com.finext.asteria.DELIVER_REMINDER"
        const val TRIGGER_AT = "trigger_at"
        private const val CHANNEL_ID = "calendar_reminders"
        private const val NOTIFICATION_ID = 0

        fun nextDailyTime(minutes: Int, now: Long = System.currentTimeMillis()): Long {
            fun timeOnDay(daysAhead: Int) = Calendar.getInstance().apply {
                timeInMillis = now
                add(Calendar.DAY_OF_YEAR, daysAhead)
                set(Calendar.HOUR_OF_DAY, minutes / 60)
                set(Calendar.MINUTE, minutes % 60)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }.timeInMillis

            val today = timeOnDay(0)
            return if (today > now) today else timeOnDay(1)
        }
    }

    private val alarms = requireNotNull(context.getSystemService(AlarmManager::class.java))
    private val notifications = requireNotNull(context.getSystemService(NotificationManager::class.java))
    // Settings are device-local and must never be restored onto another device.
    private val file = AtomicFile(File(context.noBackupFilesDir, "calendar-reminders.json"))

    fun lookup(id: String): AndroidReminder? {
        if (canNotify()) return read()[id]
        cancel(id)
        return null
    }

    fun schedule(request: AndroidReminder): String {
        if (!canNotify()) return "denied"
        val now = System.currentTimeMillis()
        val reminder = request.dailyMinutes?.let {
            request.copy(triggerAt = nextDailyTime(it, now))
        } ?: request
        if (reminder.triggerAt <= now) return "past"

        val all = read()
        val old = all.put(reminder.id, reminder)
        write(all)
        try {
            arm(reminder)
        } catch (error: Exception) {
            if (old == null) all.remove(reminder.id) else all[reminder.id] = old
            write(all)
            if (old != null) runCatching { arm(old) }
            throw error
        }
        notifications.cancel(reminder.id, NOTIFICATION_ID)
        return "scheduled"
    }

    fun cancel(id: String) {
        val all = read()
        if (all.remove(id) != null) write(all)
        clearSystemReminder(id)
    }

    fun cancelOwner(prefix: String) {
        val all = read()
        val pending = all.keys.filter { it.startsWith(prefix) }
        if (pending.isNotEmpty()) {
            pending.forEach(all::remove)
            write(all)
        }
        pending.forEach(::clearSystemReminder)
        notifications.activeNotifications.forEach {
            val tag = it.tag
            if (tag != null && tag.startsWith(prefix)) notifications.cancel(tag, NOTIFICATION_ID)
        }
    }

    fun deliver(id: String, triggerAt: Long) {
        val all = read()
        val reminder = all[id] ?: return
        val now = System.currentTimeMillis()
        if (reminder.triggerAt != triggerAt || triggerAt > now) return
        val allowed = canNotify()
        val next = reminder.dailyMinutes?.takeIf { allowed }?.let {
            reminder.copy(triggerAt = nextDailyTime(it, now))
        }
        if (next == null) all.remove(id) else all[id] = next
        write(all)
        if (next != null) arm(next)
        if (allowed) show(reminder)
    }

    fun restore() {
        val all = read()
        val now = System.currentTimeMillis()
        val allowed = canNotify()
        val active = all.values.mapNotNull { reminder ->
            val daily = reminder.dailyMinutes
            when {
                !allowed -> null
                daily != null -> reminder.copy(triggerAt = nextDailyTime(daily, now))
                reminder.triggerAt > now -> reminder
                else -> null
            }
        }
        all.keys.minus(active.map { it.id }.toSet()).forEach(::clearSystemReminder)
        write(active.associateBy { it.id })
        active.forEach(::arm)
    }

    private fun canNotify(): Boolean =
        (Build.VERSION.SDK_INT < 33 ||
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                PackageManager.PERMISSION_GRANTED) &&
            notifications.areNotificationsEnabled() &&
            (Build.VERSION.SDK_INT < 26 ||
                notifications.getNotificationChannel(CHANNEL_ID)?.importance !=
                NotificationManager.IMPORTANCE_NONE)

    private fun arm(reminder: AndroidReminder) {
        val intent = alarmIntent(reminder.id).putExtra(TRIGGER_AT, reminder.triggerAt)
        val pending = requireNotNull(
            PendingIntent.getBroadcast(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            ),
        )
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, reminder.triggerAt, pending)
    }

    private fun clearSystemReminder(id: String) {
        PendingIntent.getBroadcast(
            context,
            0,
            alarmIntent(id),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )?.let {
            alarms.cancel(it)
            it.cancel()
        }
        notifications.cancel(id, NOTIFICATION_ID)
    }

    private fun alarmIntent(id: String) =
        Intent(context, CalendarReminderReceiver::class.java)
            .setAction(DELIVERY_ACTION)
            .setData(Uri.Builder().scheme("asteria-reminder").appendPath(id).build())

    @Suppress("DEPRECATION")
    private fun show(reminder: AndroidReminder) {
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            notifications.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    context.getString(R.string.app_name),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
            Notification.Builder(context, CHANNEL_ID)
        } else {
            Notification.Builder(context).setDefaults(Notification.DEFAULT_ALL)
        }
        val launch = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .setAction(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_LAUNCHER)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val notification = builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(reminder.title)
            .setContentText(reminder.body)
            .setStyle(Notification.BigTextStyle().bigText(reminder.body))
            .setContentIntent(launch)
            .setAutoCancel(true)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .build()
        notifications.notify(reminder.id, NOTIFICATION_ID, notification)
    }

    private fun read(): MutableMap<String, AndroidReminder> {
        val doc = try {
            JSONObject(file.readFully().toString(Charsets.UTF_8))
        } catch (_: FileNotFoundException) {
            return mutableMapOf()
        }
        return doc.keys().asSequence().associateWith { id ->
            val entry = doc.getJSONObject(id)
            AndroidReminder(
                id, entry.getString("title"), entry.getString("body"),
                entry.getLong("at"), if (entry.has("daily")) entry.getInt("daily") else null,
            )
        }.toMutableMap()
    }

    private fun write(reminders: Map<String, AndroidReminder>) {
        val doc = JSONObject()
        reminders.values.forEach {
            val entry = JSONObject()
                .put("title", it.title)
                .put("body", it.body)
                .put("at", it.triggerAt)
            it.dailyMinutes?.let { minutes -> entry.put("daily", minutes) }
            doc.put(it.id, entry)
        }
        val output = file.startWrite()
        try {
            output.write(doc.toString().toByteArray(Charsets.UTF_8))
            file.finishWrite(output)
        } catch (error: Exception) {
            file.failWrite(output)
            throw error
        }
    }
}

class CalendarReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val reminders = AndroidCalendarReminders(context)
        try {
            when (intent.action) {
                AndroidCalendarReminders.DELIVERY_ACTION -> {
                    val id = intent.data?.lastPathSegment ?: return
                    reminders.deliver(id, intent.getLongExtra(AndroidCalendarReminders.TRIGGER_AT, 0))
                }
                Intent.ACTION_BOOT_COMPLETED,
                Intent.ACTION_MY_PACKAGE_REPLACED,
                Intent.ACTION_TIME_CHANGED,
                Intent.ACTION_TIMEZONE_CHANGED -> reminders.restore()
            }
        } catch (error: Exception) {
            Log.w("AsteriaReminders", "Could not update reminders: ${error.javaClass.simpleName}")
        }
    }
}
