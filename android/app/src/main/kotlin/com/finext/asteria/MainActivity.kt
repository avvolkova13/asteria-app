package com.finext.asteria

import android.os.Build
import com.google.android.gms.ads.identifier.AdvertisingIdClient
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var practiceAudio: PracticeAudioBridge? = null
    private var dictation: DictationBridge? = null
    private var calendarReminders: CalendarReminderBridge? = null

    override fun onStop() {
        dictation?.cancel()
        super.onStop()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == DictationBridge.MICROPHONE_REQUEST) {
            dictation?.onMicrophonePermission(grantResults)
        }
        if (requestCode == CalendarReminderBridge.NOTIFICATIONS_REQUEST) {
            calendarReminders?.onNotificationPermission()
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        dictation?.dispose()
        dictation = null
        practiceAudio?.dispose()
        practiceAudio = null
        calendarReminders?.dispose()
        calendarReminders = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        dictation = DictationBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        calendarReminders = CalendarReminderBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "asteria/calendar")
            .setMethodCallHandler { call, result ->
                if (call.method != "today") {
                    result.notImplemented()
                } else {
                    val identifier = call.arguments as? String
                    if (identifier == null || identifier !in java.util.TimeZone.getAvailableIDs()) {
                        result.error("unknown_timezone", null, null)
                    } else {
                        val formatter = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US)
                        formatter.timeZone = java.util.TimeZone.getTimeZone(identifier)
                        result.success(formatter.format(java.util.Date()))
                    }
                }
            }
        practiceAudio = PracticeAudioBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "asteria/analytics-device")
            .setMethodCallHandler { call, result ->
                if (call.method != "read") {
                    result.notImplemented()
                } else {
                    val app = applicationContext
                    Thread {
                        val context = mutableMapOf<String, Any>("os" to Build.VERSION.RELEASE)
                        try {
                            val info = AdvertisingIdClient.getAdvertisingIdInfo(app)
                            context["aie"] = !info.isLimitAdTrackingEnabled
                            val id = info.id
                            if (!info.isLimitAdTrackingEnabled && !id.isNullOrBlank() &&
                                id != "00000000-0000-0000-0000-000000000000") {
                                context["advertising_id"] = id
                            }
                        } catch (_: Exception) {
                            // No Play services or unavailable ID: never reuse a cached identifier.
                            context["aie"] = false
                        }
                        runOnUiThread { result.success(context) }
                    }.start()
                }
            }
    }
}
