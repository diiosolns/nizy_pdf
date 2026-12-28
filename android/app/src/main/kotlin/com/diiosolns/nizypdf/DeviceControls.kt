package com.diiosolns.nizypdf

import android.app.Activity
import android.content.Intent
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** The screen and the share sheet. The Dart side is `device.dart`. */
class DeviceControls(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "nizy_pdf/device")

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "keepScreenOn" -> {
                    keepScreenOn(call.argument<Boolean>("on")!!)
                    result.success(null)
                }
                "shareText" -> {
                    shareText(call.argument<String>("text")!!)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        keepScreenOn(false)
    }

    /** Android ignores this by itself while the app is in the background. */
    private fun keepScreenOn(on: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (on) activity.window.addFlags(flag) else activity.window.clearFlags(flag)
    }

    private fun shareText(text: String) {
        val send = Intent(Intent.ACTION_SEND)
            .setType("text/plain")
            .putExtra(Intent.EXTRA_TEXT, text)
        activity.startActivity(Intent.createChooser(send, null))
    }
}
