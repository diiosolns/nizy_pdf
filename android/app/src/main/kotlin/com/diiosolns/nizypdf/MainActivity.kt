package com.diiosolns.nizypdf

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var documents: DocumentAccess? = null
    private var device: DeviceControls? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Coming back from the recent apps list, or after Android closed the
        // app, repeats the old intent. That file was already opened.
        val repeated = savedInstanceState != null ||
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (repeated) intent = Intent(Intent.ACTION_MAIN)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        documents = DocumentAccess(this, flutterEngine.dartExecutor.binaryMessenger).also {
            it.receive(intent)
        }
        device = DeviceControls(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        documents?.dispose()
        documents = null
        device?.dispose()
        device = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        documents?.receive(intent)
    }

    @Deprecated("FlutterActivity is not a ComponentActivity, so the newer API is not available.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (documents?.onActivityResult(requestCode, resultCode, data) != true) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
        }
    }
}
