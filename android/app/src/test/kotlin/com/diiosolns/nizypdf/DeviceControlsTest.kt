package com.diiosolns.nizypdf

import android.app.Activity
import android.content.Intent
import android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

@RunWith(RobolectricTestRunner::class)
class DeviceControlsTest {
    private val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    private val messenger = FakeMessenger()
    private val controls = DeviceControls(activity, messenger)

    private fun staysOn() = activity.window.attributes.flags and FLAG_KEEP_SCREEN_ON != 0

    @Test
    fun `the screen stays on only while asked`() {
        messenger.call("keepScreenOn", "on" to true)
        assertTrue(staysOn())
        messenger.call("keepScreenOn", "on" to false)
        assertFalse(staysOn())

        messenger.call("keepScreenOn", "on" to true)
        controls.dispose()
        assertFalse(staysOn())
    }

    @Test
    fun `a text goes to the share sheet`() {
        messenger.call("shareText", "text" to "Try Nizy PDF")
        val chooser = shadowOf(activity).nextStartedActivity
        @Suppress("DEPRECATION")
        val send = chooser.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)!!
        assertEquals("text/plain", send.type)
        assertEquals("Try Nizy PDF", send.getStringExtra(Intent.EXTRA_TEXT))
    }
}
