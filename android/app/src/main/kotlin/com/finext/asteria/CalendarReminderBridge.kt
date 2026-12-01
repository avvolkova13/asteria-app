package com.finext.asteria

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

internal class CalendarReminderBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) {
    companion object {
        const val NOTIFICATIONS_REQUEST = 51918
        private val ownerPrefix = Regex("asteria\\.plan\\.[0-9a-f]{64}\\.")
        private val reminderId = Regex(
            ownerPrefix.pattern + "(?:[0-9a-f]{64}|daily\\.(?:lunarCalendar|affirmations))",
        )
    }

    private data class PermissionRequest(
        val reminder: AndroidReminder,
        val result: MethodChannel.Result,
    )

    private val reminders = AndroidCalendarReminders(activity.applicationContext)
    private val channel = MethodChannel(messenger, "asteria/calendar-plan-reminders")
    private var awaitingPermission: PermissionRequest? = null
    private var requestingPermission = false

    init {
        channel.setMethodCallHandler { call, result ->
            try {
                handle(call, result)
            } catch (_: Exception) {
                result.error("reminder_failed", null, null)
            }
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "cancelOwner") {
            val prefix = requireNotNull(call.argument<String>("prefix"))
            require(ownerPrefix.matches(prefix))
            cancelPermissionRequest { it.startsWith(prefix) }
            reminders.cancelOwner(prefix)
            result.success(null)
            return
        }

        val id = requireNotNull(call.argument<String>("id"))
        require(reminderId.matches(id))
        when (call.method) {
            "dailyTime" -> result.success(reminders.lookup(id)?.dailyMinutes)
            "scheduledTime" -> result.success(
                reminders.lookup(id)?.takeIf { it.dailyMinutes == null }?.triggerAt,
            )
            "cancel" -> {
                cancelPermissionRequest { it == id }
                reminders.cancel(id)
                result.success(null)
            }
            "schedule", "scheduleDaily" -> {
                val title = requireNotNull(call.argument<String>("title"))
                val body = requireNotNull(call.argument<String>("body"))
                val isDaily = call.method == "scheduleDaily"
                require(isDaily == id.contains(".daily."))
                val minutes = if (isDaily) {
                    requireNotNull(call.argument<Int>("minutes")).also { require(it in 0..1439) }
                } else {
                    null
                }
                val at = if (minutes == null) {
                    requireNotNull(call.argument<Number>("at")).toLong()
                } else {
                    AndroidCalendarReminders.nextDailyTime(minutes)
                }
                if (at <= System.currentTimeMillis()) {
                    result.success("past")
                    return
                }
                schedule(AndroidReminder(id, title, body, at, minutes), result)
            }
            else -> result.notImplemented()
        }
    }

    private fun schedule(reminder: AndroidReminder, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= 33 &&
            activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            if (requestingPermission) {
                result.success("unavailable")
                return
            }
            awaitingPermission = PermissionRequest(reminder, result)
            requestingPermission = true
            try {
                activity.requestPermissions(
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    NOTIFICATIONS_REQUEST,
                )
            } catch (error: Exception) {
                awaitingPermission = null
                requestingPermission = false
                throw error
            }
            return
        }
        result.success(reminders.schedule(reminder))
    }

    fun onNotificationPermission() {
        requestingPermission = false
        val pending = awaitingPermission ?: return
        awaitingPermission = null
        try {
            pending.result.success(reminders.schedule(pending.reminder))
        } catch (_: Exception) {
            pending.result.error("reminder_failed", null, null)
        }
    }

    private fun cancelPermissionRequest(matches: (String) -> Boolean) {
        val pending = awaitingPermission ?: return
        if (!matches(pending.reminder.id)) return
        awaitingPermission = null
        pending.result.success("unavailable")
    }

    fun dispose() {
        cancelPermissionRequest { true }
        channel.setMethodCallHandler(null)
    }
}
