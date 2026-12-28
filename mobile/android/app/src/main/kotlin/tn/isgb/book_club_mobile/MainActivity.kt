package tn.isgb.book_club_mobile

import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.pdf.PdfRenderer
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "book_club/pdf_reader"
    private val rendererExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var fileDescriptor: ParcelFileDescriptor? = null
    private var pdfRenderer: PdfRenderer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openPdf" -> {
                        val path = call.arguments as? String
                        if (path == null) {
                            result.error("bad_path", "PDF path is missing", null)
                        } else {
                            rendererExecutor.execute {
                                try {
                                    closeRenderer()
                                    fileDescriptor = ParcelFileDescriptor.open(File(path), ParcelFileDescriptor.MODE_READ_ONLY)
                                    pdfRenderer = PdfRenderer(fileDescriptor!!)
                                    val count = pdfRenderer!!.pageCount
                                    mainHandler.post { result.success(count) }
                                } catch (error: Exception) {
                                    closeRenderer()
                                    mainHandler.post { result.error("open_failed", error.message, null) }
                                }
                            }
                        }
                    }
                    "renderPage" -> {
                        val pageIndex = call.argument<Int>("page")
                        val targetWidth = call.argument<Int>("width")
                        if (pageIndex == null || targetWidth == null) {
                            result.error("bad_arguments", "Page and width are required", null)
                        } else {
                            rendererExecutor.execute {
                                try {
                                    val renderer = pdfRenderer ?: error("No PDF is open")
                                    require(pageIndex in 0 until renderer.pageCount) { "Page is outside the document" }
                                    renderer.openPage(pageIndex).use { page ->
                                        val width = targetWidth.coerceIn(720, 1800)
                                        val height = (width.toDouble() * page.height / page.width).toInt().coerceAtLeast(1)
                                        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                                        bitmap.eraseColor(Color.WHITE)
                                        page.render(bitmap, null, Matrix(), PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                                        val stream = ByteArrayOutputStream()
                                        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                                        bitmap.recycle()
                                        mainHandler.post { result.success(stream.toByteArray()) }
                                    }
                                } catch (error: Exception) {
                                    mainHandler.post { result.error("render_failed", error.message, null) }
                                }
                            }
                        }
                    }
                    "closePdf" -> rendererExecutor.execute {
                        closeRenderer()
                        mainHandler.post { result.success(null) }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun closeRenderer() {
        pdfRenderer?.close()
        pdfRenderer = null
        fileDescriptor?.close()
        fileDescriptor = null
    }

    override fun onDestroy() {
        rendererExecutor.execute { closeRenderer() }
        rendererExecutor.shutdown()
        super.onDestroy()
    }
}
