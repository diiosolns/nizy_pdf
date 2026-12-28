package com.diiosolns.nizypdf

import android.app.Activity
import android.content.ClipData
import android.content.ContentProvider
import android.content.ContentValues
import android.content.Intent
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract.Document
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileNotFoundException
import java.nio.ByteBuffer
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.android.controller.ActivityController

/** Talks to DocumentAccess the way Dart does, with a provider like another app's. */
@RunWith(RobolectricTestRunner::class)
class DocumentAccessTest {
    private class Messenger : BinaryMessenger {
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

    class OtherApp : ContentProvider() {
        override fun onCreate() = true

        override fun query(
            uri: Uri, projection: Array<String>?, selection: String?,
            arguments: Array<String>?, order: String?,
        ): Cursor? {
            if (uri.lastPathSegment == "gone") return null
            if (uri.lastPathSegment == "secret") throw SecurityException("private name.pdf")
            return MatrixCursor(
                arrayOf(
                    OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE,
                    Document.COLUMN_LAST_MODIFIED, Document.COLUMN_FLAGS,
                ),
            ).apply {
                addRow(arrayOf<Any>("Report.pdf", CONTENT.size, 1000L, Document.FLAG_SUPPORTS_RENAME))
            }
        }

        override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
            when (uri.lastPathSegment) {
                "gone" -> throw FileNotFoundException("private name.pdf")
                "secret" -> throw SecurityException("private name.pdf")
            }
            val file = File(context!!.cacheDir, "original.pdf")
            file.writeBytes(CONTENT)
            return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
        }

        override fun getType(uri: Uri) = "application/pdf"
        override fun insert(uri: Uri, values: ContentValues?): Uri? = null
        override fun delete(uri: Uri, where: String?, arguments: Array<String>?) = 0
        override fun update(
            uri: Uri, values: ContentValues?, where: String?, arguments: Array<String>?,
        ) = 0
    }

    private lateinit var controller: ActivityController<Activity>
    private lateinit var messenger: Messenger
    private lateinit var access: DocumentAccess
    private val activity get() = controller.get()

    @Before
    fun setUp() {
        Robolectric.setupContentProvider(OtherApp::class.java, AUTHORITY)
        controller = Robolectric.buildActivity(Activity::class.java).setup()
        messenger = Messenger()
        access = DocumentAccess(activity, messenger)
    }

    private fun view(uri: String) = Intent(Intent.ACTION_VIEW).setData(Uri.parse(uri))

    @Test
    fun `a viewed file is handed over once`() {
        access.receive(view(FILE))
        assertEquals(listOf("incoming"), messenger.sent)
        assertEquals(FILE, messenger.call("takeIncoming"))
        assertNull(messenger.call("takeIncoming"))
    }

    @Test
    fun `a shared file is handed over`() {
        access.receive(
            Intent(Intent.ACTION_SEND).putExtra(Intent.EXTRA_STREAM, Uri.parse(FILE)),
        )
        assertEquals(FILE, messenger.call("takeIncoming"))
    }

    @Test
    fun `a path or a plain start is ignored`() {
        access.receive(view("file:///data/data/com.diiosolns.nizypdf/files/library/library.sqlite"))
        access.receive(Intent(Intent.ACTION_MAIN))
        assertNull(messenger.call("takeIncoming"))
    }

    @Test
    fun `a borrowed file is described as borrowed`() {
        val details = messenger.call("describe", "uri" to FILE) as Map<*, *>
        assertEquals("Report.pdf", details["name"])
        assertEquals(CONTENT.size, (details["size"] as Number).toInt())
        assertEquals(1000, (details["modified"] as Number).toInt())
        assertEquals(false, details["persistent"])
        assertEquals(false, details["canRename"])
    }

    @Test
    fun `a picked file stays accessible until released`() {
        pick(FILE)
        val details = messenger.call("describe", "uri" to FILE) as Map<*, *>
        assertEquals(true, details["persistent"])
        assertEquals(true, details["canRename"])
        messenger.call("release", "uri" to FILE)
        assertTrue(activity.contentResolver.persistedUriPermissions.isEmpty())
    }

    @Test
    fun `a choice that arrives after a restart is not lost`() {
        access.onActivityResult(PICK, Activity.RESULT_OK, picked(FILE))
        assertEquals(FILE, messenger.call("takeIncoming"))
    }

    @Test
    fun `a file copies whole`() {
        val target = File(activity.filesDir, "copy.pdf")
        assertNull(messenger.call("copy", "uri" to FILE, "path" to target.path))
        assertArrayEquals(CONTENT, target.readBytes())
    }

    @Test
    fun `errors carry a code and no file name`() {
        assertEquals("error:not_found", messenger.call("open", "uri" to "$ROOT/gone"))
        assertEquals("error:access_lost", messenger.call("open", "uri" to "$ROOT/secret"))
    }

    @Test
    fun `an unclear answer does not mark a file as missing`() {
        val files = listOf(FILE, "$ROOT/gone", "$ROOT/secret").map { mapOf("uri" to it) }
        assertEquals(listOf(true, null, false), messenger.call("exists", "files" to files))
    }

    @Test
    fun `sharing lends the file to the chosen app`() {
        messenger.call("share", "uri" to FILE, "name" to "Report.pdf")
        val chooser = shadowOf(activity).nextStartedActivity
        @Suppress("DEPRECATION")
        val send = chooser.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)!!
        assertEquals("application/pdf", send.type)
        assertEquals(Uri.parse(FILE), send.clipData!!.getItemAt(0).uri)
        assertTrue(send.flags and Intent.FLAG_GRANT_READ_URI_PERMISSION != 0)
    }

    @Test
    fun `several files can be picked at once`() {
        var answer: Any? = null
        messenger.start("pickMany") { answer = it }
        val intent = shadowOf(activity).nextStartedActivity
        assertTrue(intent.getBooleanExtra(Intent.EXTRA_ALLOW_MULTIPLE, false))
        val data = picked(FILE).apply {
            clipData = ClipData.newRawUri(null, Uri.parse(FILE)).apply {
                addItem(ClipData.Item(Uri.parse("$ROOT/second")))
            }
        }
        access.onActivityResult(PICK, Activity.RESULT_OK, data)
        assertEquals(listOf(FILE, "$ROOT/second"), answer)
        messenger.start("pickMany") { answer = it }
        access.onActivityResult(PICK, Activity.RESULT_CANCELED, null)
        assertEquals(emptyList<String>(), answer)
    }

    @Test
    fun `a copy is written to the place the user chose`() {
        val source = File(activity.filesDir, "result.pdf").apply { writeBytes(CONTENT) }
        val target = ByteArrayOutputStream()
        shadowOf(activity.contentResolver).registerOutputStream(Uri.parse("$ROOT/new"), target)
        var answer: Any? = null
        messenger.start("save", "path" to source.path, "name" to "Result.pdf") { answer = it }
        val intent = shadowOf(activity).nextStartedActivity
        assertEquals(Intent.ACTION_CREATE_DOCUMENT, intent.action)
        assertEquals("Result.pdf", intent.getStringExtra(Intent.EXTRA_TITLE))
        access.onActivityResult(SAVE, Activity.RESULT_OK, picked("$ROOT/new"))
        messenger.waitFor { answer != null }
        assertEquals(true, answer)
        assertArrayEquals(CONTENT, target.toByteArray())
    }

    @Test
    fun `closing the save screen saves nothing`() {
        var answer: Any? = null
        messenger.start("save", "path" to "result.pdf", "name" to "Result.pdf") { answer = it }
        access.onActivityResult(SAVE, Activity.RESULT_CANCELED, null)
        assertEquals(false, answer)
    }

    @Test
    fun `free space is told`() {
        val free = messenger.call("freeSpace", "path" to activity.filesDir.path) as Number
        assertTrue(free.toLong() >= 0)
    }

    private fun picked(uri: String) = Intent().setData(Uri.parse(uri)).addFlags(
        Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
            Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
    )

    private fun pick(uri: String) =
        access.onActivityResult(PICK, Activity.RESULT_OK, picked(uri))

    private companion object {
        const val PICK = 4001
        const val SAVE = 4002
        const val AUTHORITY = "other.app"
        const val ROOT = "content://$AUTHORITY"
        const val FILE = "$ROOT/report"
        val CONTENT = ByteArray(300_000) { (it % 251).toByte() }
    }
}
