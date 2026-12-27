package com.diiosolns.nizypdf

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.print.PrintManager
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.provider.OpenableColumns
import android.system.ErrnoException
import android.system.Os
import android.system.OsConstants
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.util.concurrent.Executors

/** Files outside the app. The Dart side is `document_access.dart`. */
class DocumentAccess(private val activity: Activity, messenger: BinaryMessenger) {
    private class Failure(val code: String) : Exception(code)

    private val channel = MethodChannel(messenger, "nizy_pdf/documents")
    private val resolver: ContentResolver = activity.contentResolver
    private val main = Handler(Looper.getMainLooper())

    // More than one thread, because a cloud file can block for a long time.
    private val background = Executors.newCachedThreadPool()

    private var pickResult: MethodChannel.Result? = null
    private var incoming: Uri? = null

    init {
        channel.setMethodCallHandler(::onCall)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        background.shutdown()
    }

    /** Takes a file that another app sent. */
    fun receive(intent: Intent) {
        val uri = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> sentFile(intent)
            else -> null
        }
        // Other schemes could name files inside this app.
        if (uri?.scheme != ContentResolver.SCHEME_CONTENT) return
        if (intent.flags and Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION != 0) {
            keepAccess(uri, intent.flags)
        }
        deliver(uri)
    }

    private fun sentFile(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }

    private fun deliver(uri: Uri) {
        incoming = uri
        channel.invokeMethod("incoming", null)
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK) return false
        val uri = data?.data.takeIf { resultCode == Activity.RESULT_OK }
        if (uri != null) keepAccess(uri, data!!.flags)
        val waiting = pickResult
        pickResult = null
        when {
            waiting != null -> waiting.success(uri?.toString())
            // Android closed the app while the picker was open.
            uri != null -> deliver(uri)
        }
        return true
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pick" -> pick(result)
            "takeIncoming" -> {
                result.success(incoming?.toString())
                incoming = null
            }
            "describe" -> work(result) { describe(call.uri()) }
            "open" -> work(result) { open(call.uri()) }
            "copy" -> work(result) { copy(call.uri(), File(call.argument<String>("path")!!)) }
            "exists" -> work(result) {
                call.argument<List<Map<String, Any?>>>("files")!!
                    .map { exists(Uri.parse(it["uri"] as String)) }
            }
            "rename" -> work(result) { rename(call.uri(), call.argument<String>("name")!!) }
            "share" -> respond(result) { share(call) }
            "print" -> print(call, result)
            "release" -> work(result) { release(call.uri()) }
            else -> result.notImplemented()
        }
    }

    private fun MethodCall.uri(): Uri = Uri.parse(argument<String>("uri")!!)

    private fun work(result: MethodChannel.Result, action: () -> Any?) {
        background.execute { respond(result, action) }
    }

    private fun respond(result: MethodChannel.Result, action: () -> Any?) {
        val reply: () -> Unit = try {
            val value = action()
            val sent = if (value == Unit) null else value
            ({ result.success(sent) })
        } catch (error: Exception) {
            val code = codeOf(error)
            // The message is left out, because it can hold a file name.
            ({ result.error(code, null, null) })
        }
        main.post(reply)
    }

    private fun codeOf(error: Exception): String = when {
        error is Failure -> error.code
        error is SecurityException -> "access_lost"
        error is FileNotFoundException -> "not_found"
        error is IOException && (error.cause as? ErrnoException)?.errno == OsConstants.ENOSPC ->
            "low_storage"
        else -> "unknown"
    }

    private fun pick(result: MethodChannel.Result) {
        if (pickResult != null) return result.success(null)
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(PDF)
        try {
            pickResult = result
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, PICK)
        } catch (_: ActivityNotFoundException) {
            pickResult = null
            result.error("unknown", null, null)
        }
    }

    private fun keepAccess(uri: Uri, flags: Int) {
        val granted = flags and READ_WRITE
        for (mode in listOf(granted, Intent.FLAG_GRANT_READ_URI_PERMISSION)) {
            try {
                resolver.takePersistableUriPermission(uri, mode)
                return
            } catch (_: SecurityException) {
                // Try reading only, then go on with access for now.
            } catch (_: IllegalArgumentException) {
                // No flags were granted.
            }
        }
    }

    private fun describe(uri: Uri): Map<String, Any?> {
        var name: String? = null
        var size: Long? = null
        var modified: Long? = null
        var flags = 0L
        try {
            resolver.query(uri, null, null, null, null)?.use { row ->
                if (!row.moveToFirst()) return@use
                fun number(column: String): Long? {
                    val index = row.getColumnIndex(column)
                    return if (index < 0 || row.isNull(index)) null else row.getLong(index)
                }
                val nameIndex = row.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (nameIndex >= 0) name = row.getString(nameIndex)
                size = number(OpenableColumns.SIZE)
                modified = number(Document.COLUMN_LAST_MODIFIED)
                flags = number(Document.COLUMN_FLAGS) ?: 0
            }
        } catch (error: SecurityException) {
            throw error
        } catch (_: Exception) {
            // Some providers cannot be asked, but the file may still open.
        }
        val held = resolver.persistedUriPermissions.firstOrNull { it.uri == uri }
        return mapOf(
            "uri" to uri.toString(),
            "name" to (name?.takeIf { it.isNotBlank() }
                ?: uri.lastPathSegment?.substringAfterLast('/')?.takeIf { it.isNotBlank() }
                ?: "PDF"),
            // Providers use 0 or -1 for "not known".
            "size" to size?.takeIf { it > 0 },
            "modified" to modified?.takeIf { it > 0 },
            "persistent" to (held?.isReadPermission == true),
            "canRename" to (held?.isWritePermission == true &&
                flags and Document.FLAG_SUPPORTS_RENAME.toLong() != 0L),
        )
    }

    private fun open(uri: Uri): Map<String, Any?>? {
        val file = resolver.openFileDescriptor(uri, "r") ?: throw Failure("not_found")
        val size = file.statSize
        val seekable = size >= 0 && try {
            Os.lseek(file.fileDescriptor, 0, OsConstants.SEEK_SET)
            true
        } catch (_: ErrnoException) {
            false
        }
        if (!seekable) {
            file.close()
            return null
        }
        // Dart owns the descriptor from here and closes it.
        return mapOf("descriptor" to file.detachFd(), "size" to size)
    }

    private fun copy(uri: Uri, target: File) {
        resolver.openAssetFileDescriptor(uri, "r")?.use { file ->
            val folder = target.parentFile!!
            if (file.length > folder.usableSpace - SPARE_SPACE) throw Failure("low_storage")
            file.createInputStream().use { input ->
                target.outputStream().use { output -> input.copyTo(output, 256 * 1024) }
            }
        } ?: throw Failure("not_found")
    }

    /** Null when the provider's answer proves nothing, as with a cloud provider offline. */
    private fun exists(uri: Uri): Boolean? = try {
        val found = resolver.query(uri, arrayOf(Document.COLUMN_DOCUMENT_ID), null, null, null)
            ?.use { it.moveToFirst() }
        if (found == true) true else if (uri.authority in LOCAL_PROVIDERS) false else null
    } catch (_: SecurityException) {
        false
    } catch (_: Exception) {
        if (uri.authority in LOCAL_PROVIDERS) false else null
    }

    private fun rename(uri: Uri, name: String): Map<String, Any?> {
        val renamed = DocumentsContract.renameDocument(resolver, uri, name) ?: uri
        if (renamed != uri) keepAccess(renamed, READ_WRITE)
        return describe(renamed)
    }

    private fun share(call: MethodCall) {
        val path = call.argument<String>("path")
        val name = call.argument<String>("name")!!
        val uri = if (path == null) {
            call.uri()
        } else {
            FileProvider.getUriForFile(activity, "${activity.packageName}.files", File(path), name)
        }
        val send = Intent(Intent.ACTION_SEND)
            .setType(PDF)
            .putExtra(Intent.EXTRA_STREAM, uri)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        send.clipData = ClipData.newRawUri(null, uri)
        activity.startActivity(Intent.createChooser(send, null))
    }

    /** Answers when Android no longer needs the file, also when nothing was printed. */
    private fun print(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val uri = if (path == null) call.uri() else null
        val name = call.argument<String>("name")!!
        val document = PdfPrintAdapter(
            name = name,
            pages = call.argument<Int>("pages")!!,
            background = background,
            open = {
                if (uri == null) File(path!!).inputStream()
                else resolver.openInputStream(uri) ?: throw FileNotFoundException()
            },
            finished = { result.success(null) },
        )
        try {
            val manager = activity.getSystemService(PrintManager::class.java)
                ?: throw Failure("cannot_print")
            manager.print(name, document, null)
        } catch (_: Exception) {
            result.error("cannot_print", null, null)
        }
    }

    private fun release(uri: Uri) {
        val held = resolver.persistedUriPermissions.firstOrNull { it.uri == uri } ?: return
        val mode = (if (held.isReadPermission) Intent.FLAG_GRANT_READ_URI_PERMISSION else 0) or
            (if (held.isWritePermission) Intent.FLAG_GRANT_WRITE_URI_PERMISSION else 0)
        resolver.releasePersistableUriPermission(uri, mode)
    }

    private companion object {
        const val PICK = 4001
        const val PDF = "application/pdf"
        const val SPARE_SPACE = 20L * 1024 * 1024
        const val READ_WRITE = Intent.FLAG_GRANT_READ_URI_PERMISSION or
            Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        val LOCAL_PROVIDERS = setOf(
            "com.android.externalstorage.documents",
            "com.android.providers.downloads.documents",
            "com.android.providers.media.documents",
        )
    }
}
