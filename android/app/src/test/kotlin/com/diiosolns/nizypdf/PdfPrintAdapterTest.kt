package com.diiosolns.nizypdf

import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintCallbacks
import android.print.PrintDocumentInfo
import java.io.File
import java.io.FileNotFoundException
import java.io.InputStream
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class PdfPrintAdapterTest {
    private val content = ByteArray(600_000) { (it % 251).toByte() }
    private val target = File.createTempFile("print", ".pdf").apply { deleteOnExit() }
    private val results = mutableListOf<Any>()
    private var finished = false

    private fun adapter(open: () -> InputStream = { content.inputStream() }) = PdfPrintAdapter(
        name = "Report.pdf",
        pages = 9,
        background = { it.run() },
        open = open,
        finished = { finished = true },
    )

    private fun PdfPrintAdapter.write(cancelled: CancellationSignal = CancellationSignal()) =
        onWrite(
            arrayOf(PageRange.ALL_PAGES),
            ParcelFileDescriptor.open(target, ParcelFileDescriptor.MODE_WRITE_ONLY),
            cancelled,
            PrintCallbacks.write(results),
        )

    @Test
    fun `tells the name and number of pages`() {
        val paper = PrintAttributes.Builder().build()
        adapter().onLayout(null, paper, CancellationSignal(), PrintCallbacks.layout(results), null)
        val info = results.single() as PrintDocumentInfo
        assertEquals("Report.pdf", info.name)
        assertEquals(9, info.pageCount)
    }

    @Test
    fun `writes the whole file`() {
        adapter().write()
        assertEquals(listOf<Any>("finished"), results)
        assertArrayEquals(content, target.readBytes())
    }

    @Test
    fun `stops when cancelled`() {
        adapter().write(CancellationSignal().apply { cancel() })
        assertEquals(listOf<Any>("cancelled"), results)
        assertEquals(0, target.length())
    }

    @Test
    fun `a file that is gone or withdrawn is a failure`() {
        adapter { throw FileNotFoundException("private name.pdf") }.write()
        adapter { throw SecurityException("private name.pdf") }.write()
        assertEquals(listOf<Any>("failed", "failed"), results)
    }

    @Test
    fun `says when Android is done`() {
        adapter().onFinish()
        assertTrue(finished)
    }
}
