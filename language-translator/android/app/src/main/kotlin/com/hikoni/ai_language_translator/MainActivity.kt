package com.hikoni.ai_language_translator

import com.tom_roush.pdfbox.android.PDFBoxResourceLoader
import com.tom_roush.pdfbox.pdmodel.PDDocument
import com.tom_roush.pdfbox.text.PDFTextStripper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PDFBoxResourceLoader.init(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "translator/documents")
            .setMethodCallHandler { call, result ->
                val path = call.arguments as? String
                if (call.method != "readPdf" || path == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                Thread {
                    try {
                        val text = PDDocument.load(File(path)).use { document ->
                            require(!document.isEncrypted || document.currentAccessPermission.canExtractContent())
                            require(document.numberOfPages <= 200)
                            PDFTextStripper().getText(document)
                        }
                        runOnUiThread { result.success(text) }
                    } catch (_: Exception) {
                        runOnUiThread {
                            result.error("pdf_unreadable", "Could not read this PDF. Check whether it is damaged, protected, or over 200 pages.", null)
                        }
                    }
                }.start()
            }
    }
}
