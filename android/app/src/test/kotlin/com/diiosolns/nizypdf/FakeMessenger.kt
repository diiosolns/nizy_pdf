package com.diiosolns.nizypdf

import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import java.nio.ByteBuffer
import org.junit.Assert.fail
import org.robolectric.Shadows.shadowOf

/** Calls the Kotlin side the way Dart does. */
class FakeMessenger : BinaryMessenger {
    private val codec = StandardMethodCodec.INSTANCE
    private var handler: BinaryMessenger.BinaryMessageHandler? = null
    val sent = mutableListOf<String>()

    override fun send(channel: String, message: ByteBuffer?) = send(channel, message, null)

    override fun send(
        channel: String,
        message: ByteBuffer?,
        callback: BinaryMessenger.BinaryReply?,
    ) {
        message!!.flip()
        sent += codec.decodeMethodCall(message).method
    }

    override fun setMessageHandler(
        channel: String,
        handler: BinaryMessenger.BinaryMessageHandler?,
    ) {
        this.handler = handler
    }

    /** Hands the result to [answer], or the error code after "error:". */
    fun start(method: String, vararg arguments: Pair<String, Any?>, answer: (Any?) -> Unit) {
        val message = codec.encodeMethodCall(MethodCall(method, mapOf(*arguments)))
        message.flip()
        handler!!.onMessage(message) { reply ->
            reply!!.flip()
            val result: Any? = try {
                codec.decodeEnvelope(reply)
            } catch (error: io.flutter.plugin.common.FlutterException) {
                "error:${error.code}"
            }
            answer(result)
        }
    }

    fun waitFor(done: () -> Boolean) {
        repeat(200) {
            shadowOf(Looper.getMainLooper()).idle()
            if (done()) return
            Thread.sleep(10)
        }
        fail("No answer")
    }

    fun call(method: String, vararg arguments: Pair<String, Any?>): Any? {
        var done = false
        var result: Any? = null
        start(method, *arguments) {
            result = it
            done = true
        }
        waitFor { done }
        return result
    }
}
