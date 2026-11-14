package com.zolan.mobile

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.os.SystemClock
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val handler = Handler(Looper.getMainLooper())
    private val clearRunnable = Runnable { clearClipboardIfOurs() }
    private var clipLabel: String? = null
    private var clipSetAt = 0L
    private var clipLifetimeMillis = DEFAULT_CLIP_LIFETIME_MILLIS
    private var clipSetCount = 0
    private var holdsCoverOnResume = false
    private var resumeCover: View? = null
    private val dropCoverRunnable = Runnable { dropResumeCover() }

    override fun onCreate(savedInstanceState: Bundle?) {
        hideFromRecents()
        super.onCreate(savedInstanceState)
        window.decorView.filterTouchesWhenObscured = true
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURE_WINDOW_CHANNEL)
            .setMethodCallHandler { call, result -> handleSecureWindow(call, result) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CLIPBOARD_CHANNEL)
            .setMethodCallHandler { call, result -> handleClipboard(call, result) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_LOCK_CHANNEL)
            .setMethodCallHandler { call, result -> handleAppLock(call, result) }
    }

    override fun onStop() {
        super.onStop()
        if (holdsCoverOnResume) raiseResumeCover()
    }

    override fun onResume() {
        super.onResume()
        if (resumeCover != null) {
            handler.removeCallbacks(dropCoverRunnable)
            handler.postDelayed(dropCoverRunnable, COVER_FALLBACK_MILLIS)
        }
        if (clipLabel != null && SystemClock.elapsedRealtime() - clipSetAt >= clipLifetimeMillis) {
            clearClipboardIfOurs()
        }
    }

    private fun handleAppLock(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "holdCoverOnResume" -> {
                holdsCoverOnResume = true
                result.success(null)
            }
            "releaseCover" -> {
                dropResumeCover()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun raiseResumeCover() {
        if (resumeCover != null) return
        val cover = View(this)
        cover.setBackgroundColor(Color.WHITE)
        addContentView(
            cover,
            ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT),
        )
        resumeCover = cover
    }

    private fun dropResumeCover() {
        handler.removeCallbacks(dropCoverRunnable)
        val cover = resumeCover ?: return
        (cover.parent as? ViewGroup)?.removeView(cover)
        resumeCover = null
    }

    private fun handleClipboard(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "copySensitive" -> {
                val value = call.argument<String>("value")
                if (value == null) {
                    result.error("bad_arguments", "value is required", null)
                    return
                }
                val seconds = call.argument<Int>("lifetimeSeconds") ?: 60
                copySensitive(value, seconds * 1000L)
                result.success(null)
            }
            "clearIfOurs" -> {
                clearClipboardIfOurs()
                result.success(null)
            }
            "debugReadout" -> result.success(clipboardReadout())
            else -> result.notImplemented()
        }
    }

    private fun clipboard() = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager

    private fun copySensitive(value: String, lifetimeMillis: Long) {
        val label = "zolan.sensitive.${SystemClock.elapsedRealtimeNanos()}"
        val clip = ClipData.newPlainText(label, value)
        clip.description.extras = PersistableBundle().apply { putBoolean(EXTRA_IS_SENSITIVE, true) }
        clipboard().setPrimaryClip(clip)
        clipLabel = label
        clipSetAt = SystemClock.elapsedRealtime()
        clipLifetimeMillis = lifetimeMillis
        clipSetCount++
        handler.removeCallbacks(clearRunnable)
        handler.postDelayed(clearRunnable, lifetimeMillis)
    }

    private fun isOurClip(): Boolean {
        val label = clipLabel ?: return false
        return clipboard().primaryClipDescription?.label?.toString() == label
    }

    private fun clearClipboardIfOurs() {
        handler.removeCallbacks(clearRunnable)
        if (isOurClip()) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                clipboard().clearPrimaryClip()
            } else {
                clipboard().setPrimaryClip(ClipData.newPlainText("", ""))
            }
        }
        clipLabel = null
    }

    private fun clipboardReadout(): Map<String, Any?> {
        val extras = clipboard().primaryClipDescription?.extras
        return mapOf(
            "platform" to "android",
            "setCount" to clipSetCount,
            "isOurs" to isOurClip(),
            "markedSensitive" to (extras?.getBoolean(EXTRA_IS_SENSITIVE, false) ?: false),
            "lifetimeSeconds" to clipLifetimeMillis / 1000,
            "ageSeconds" to if (clipLabel == null) null else (SystemClock.elapsedRealtime() - clipSetAt) / 1000,
        )
    }

    private fun hideFromRecents() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        } else {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private fun handleSecureWindow(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "protectApp", "setCoverEnabled" -> result.success(null)
            "setSecure" -> {
                setSecure(call.argument<Boolean>("enabled") == true)
                result.success(null)
            }
            "isCaptured" -> result.success(false)
            else -> result.notImplemented()
        }
    }

    private fun setSecure(enabled: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (enabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private companion object {
        const val SECURE_WINDOW_CHANNEL = "zolan/secure_window"
        const val CLIPBOARD_CHANNEL = "zolan/clipboard"
        const val APP_LOCK_CHANNEL = "zolan/app_lock"
        const val COVER_FALLBACK_MILLIS = 1_500L
        const val EXTRA_IS_SENSITIVE = "android.content.extra.IS_SENSITIVE"
        const val DEFAULT_CLIP_LIFETIME_MILLIS = 60_000L
    }
}
