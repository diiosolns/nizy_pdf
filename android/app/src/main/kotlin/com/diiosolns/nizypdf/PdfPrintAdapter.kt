package com.diiosolns.nizypdf

import android.os.Bundle
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.print.PrintDocumentInfo
import java.io.IOException
import java.io.InputStream
import java.util.concurrent.Executor

/** Hands an existing PDF to Android's print screen without loading it into memory. */
class PdfPrintAdapter(
    private val name: String,
    private val pages: Int,
    private val background: Executor,
    private val open: () -> InputStream,
    private val finished: () -> Unit,
) : PrintDocumentAdapter() {
    override fun onLayout(
        old: PrintAttributes?,
        new: PrintAttributes,
        cancelled: CancellationSignal,
        callback: LayoutResultCallback,
        extras: Bundle?,
    ) {
        if (cancelled.isCanceled) return callback.onLayoutCancelled()
        val info = PrintDocumentInfo.Builder(name)
            .setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
            .setPageCount(pages)
            .build()
        // The pages stay as they are, whatever paper is chosen.
        callback.onLayoutFinished(info, false)
    }

    override fun onWrite(
        ranges: Array<out PageRange>,
        target: ParcelFileDescriptor,
        cancelled: CancellationSignal,
        callback: WriteResultCallback,
    ) {
        background.execute {
            try {
                ParcelFileDescriptor.AutoCloseOutputStream(target).use { output ->
                    open().use { input -> input.copyUntil(cancelled, output::write) }
                }
                if (cancelled.isCanceled) {
                    callback.onWriteCancelled()
                } else {
                    callback.onWriteFinished(arrayOf(PageRange.ALL_PAGES))
                }
            } catch (_: IOException) {
                callback.onWriteFailed(null)
            } catch (_: SecurityException) {
                callback.onWriteFailed(null)
            }
        }
    }

    private fun InputStream.copyUntil(
        cancelled: CancellationSignal,
        write: (ByteArray, Int, Int) -> Unit,
    ) {
        val buffer = ByteArray(256 * 1024)
        while (!cancelled.isCanceled) {
            val count = read(buffer)
            if (count < 0) return
            write(buffer, 0, count)
        }
    }

    override fun onFinish() = finished()
}
