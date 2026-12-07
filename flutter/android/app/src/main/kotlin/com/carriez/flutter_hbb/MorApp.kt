package com.carriez.flutter_hbb

import android.content.Context
import android.content.Intent
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

object MorApp {
    private const val logTag = "MorApp"
    private const val CONSENT_WINDOW_MS = 20_000L
    private val consentLabels = listOf(
        "התחל עכשיו", "התחלה עכשיו", "להתחיל עכשיו", "Start now", "START NOW", "התחל", "Start"
    )

    @Volatile
    private var awaitingConsentUntil = 0L

    fun isMom(ctx: Context): Boolean = ctx.resources.getBoolean(R.bool.is_mom_app)

    fun markAwaitingConsent() {
        awaitingConsentUntil = SystemClock.elapsedRealtime() + CONSENT_WINDOW_MS
    }

    fun onLoginRequest(ctx: Context) {
        if (!isMom(ctx)) return
        try {
            val pm = ctx.getSystemService(Context.POWER_SERVICE) as PowerManager
            @Suppress("DEPRECATION")
            pm.newWakeLock(
                PowerManager.SCREEN_BRIGHT_WAKE_LOCK or PowerManager.ACQUIRE_CAUSES_WAKEUP,
                "rustdesk:mor_login"
            ).acquire(15_000L)
        } catch (e: Exception) {
            Log.w(logTag, "wake failed", e)
        }
        try {
            val intent = Intent(ctx, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
            }
            ctx.startActivity(intent)
        } catch (e: Exception) {
            Log.w(logTag, "bring to front failed", e)
        }
    }

    fun onAccessibilityEvent(service: InputService, event: AccessibilityEvent) {
        if (SystemClock.elapsedRealtime() > awaitingConsentUntil) return
        if (!isMom(service)) return
        val pkg = event.packageName?.toString() ?: return
        if (pkg != "com.android.systemui" && pkg != "android") return
        val root = service.rootInActiveWindow ?: return
        for (label in consentLabels) {
            val nodes = root.findAccessibilityNodeInfosByText(label) ?: continue
            for (node in nodes) {
                if (clickable(node)?.performAction(AccessibilityNodeInfo.ACTION_CLICK) == true) {
                    awaitingConsentUntil = 0L
                    Log.d(logTag, "screen capture consent accepted")
                    return
                }
            }
        }
    }

    private fun clickable(node: AccessibilityNodeInfo?): AccessibilityNodeInfo? {
        var n = node
        var depth = 0
        while (n != null && depth < 4) {
            if (n.isClickable && n.isEnabled) return n
            n = n.parent
            depth++
        }
        return null
    }
}
