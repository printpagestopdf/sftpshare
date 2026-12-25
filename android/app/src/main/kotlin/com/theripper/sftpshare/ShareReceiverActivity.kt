package com.theripper.sftpshare

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.TransparencyMode
import io.flutter.plugin.common.MethodChannel
import android.graphics.Color
import android.provider.OpenableColumns
import android.content.pm.PackageManager
import android.content.ContentResolver
import android.view.WindowManager
import androidx.documentfile.provider.DocumentFile
import android.provider.DocumentsContract
import android.net.Uri
import java.io.ByteArrayOutputStream
/*
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener
import androidx.core.view.isVisible

*/

class ShareReceiverActivity : FlutterActivity() {
    private val CHANNEL = "com.theripper.sftpshare/intent"

    override fun getTransparencyMode(): TransparencyMode {
        //return TransparencyMode.opaque
        return TransparencyMode.transparent
    }

    override fun getInitialRoute(): String {
        return "/sharing"  
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

/*
        flutterEngine?.renderer?.let {
            // Für v2-Embedding über getFlutterView()
            window.setBackgroundDrawableResource(android.R.color.transparent)
            window.decorView.setBackgroundColor(Color.TRANSPARENT)
        }
        window.apply {
            clearFlags(WindowManager.LayoutParams.FLAG_TRANSLUCENT_STATUS)
            addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
            statusBarColor = Color.TRANSPARENT // Statusleiste transparent
            navigationBarColor = Color.TRANSPARENT // Navigationsleiste transparent
        }
        // Zusätzlicher Code, um den Hintergrund der Activity selbst transparent zu machen
        window.setBackgroundDrawableResource(android.R.color.transparent)
*/
        // Channel für Flutter
        flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
            MethodChannel(messenger, "share.receiver.channel").setMethodCallHandler { call, result ->
                if (call.method == "currentActivity") {
                    result.success("ShareReceiver")
                } else {
                    result.notImplemented()
                }
            }
        }

        MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "readFileBytes" -> {
                        val uriStr = call.argument<String>("uri")
                        if (uriStr == null) {
                            result.error("INVALID", "Missing URI", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = Uri.parse(uriStr)
                            val bytes = readBytesFromUri(uri)
                            result.success(bytes)
                        } catch (e: Exception) {
                            result.error("IO_ERROR", e.localizedMessage, null)
                        }
                    }
                    "copyFileToCache" -> {
                        val uriStr = call.argument<String>("uri")
                        if (uriStr == null) {
                            result.error("INVALID", "Missing URI", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = Uri.parse(uriStr)
                            val file = copyUriToCache(uri)
                            result.success(file.absolutePath)
                        } catch (e: Exception) {
                            result.error("IO_ERROR", e.localizedMessage, null)
                        }
                    }
                    "listFilesInDirectory" -> {
                        val uriStr = call.argument<String>("uri")
                        if (uriStr == null) {
                            result.error("INVALID_ARGS", "Missing directory uri", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uris = listFilesInDirectory(Uri.parse(uriStr))
                            result.success(uris)
                        } catch (e: Exception) {
                            result.error("LIST_ERROR", e.localizedMessage, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }


        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    // Liest Datei komplett als ByteArray
    private fun readBytesFromUri(uri: Uri): ByteArray {
        contentResolver.openInputStream(uri).use { input ->
            if (input != null) {
                val buffer = ByteArrayOutputStream()
                val data = ByteArray(4096)
                var nRead: Int
                while (input.read(data).also { nRead = it } != -1) {
                    buffer.write(data, 0, nRead)
                }
                return buffer.toByteArray()
            } else {
                throw IllegalArgumentException("Cannot open URI: $uri")
            }
        }
    }

    // Kopiert Datei in App-Cache und gibt File zurück
    private fun copyUriToCache(uri: Uri): java.io.File {
        val inputStream = contentResolver.openInputStream(uri)
            ?: throw IllegalArgumentException("Cannot open URI: $uri")

        val fileName = uri.lastPathSegment ?: "shared_file"
        val outFile = java.io.File(cacheDir, fileName)

        inputStream.use { input ->
            outFile.outputStream().use { output ->
                input.copyTo(output)
            }
        }
        return outFile
    }

    private fun listFilesInDirectory(uri: Uri): List<Map<String, Any?>> { // List<String> {
        val sharedItems = mutableListOf<Map<String, Any?>>()

        val dir = DocumentFile.fromTreeUri(this, uri) 
        if(dir == null)
        {

            val treeDocId = DocumentsContract.getTreeDocumentId(uri)
            val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(uri, treeDocId)

            val projection = arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID)

            contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
                val colIdx = cursor.getColumnIndexOrThrow(DocumentsContract.Document.COLUMN_DOCUMENT_ID)
                while (cursor.moveToNext()) {
                    val docId = cursor.getString(colIdx)
                    val docUri = DocumentsContract.buildDocumentUriUsingTree(uri, docId)
                    sharedItems.add(createShareItemMap(uri, contentResolver.getType(uri), null, null, null, "CHILDREN" ))

                }
            }
 

        } else {
            dir.listFiles().forEach{
                sharedItems.add(createShareItemMap(it.uri, contentResolver.getType(it.uri), null, null, null, "CHILDREN" ))
            }
        }

        return sharedItems
    }

    private fun handleIntent(intent: Intent?) {
        val sharedItems = mutableListOf<Map<String, Any?>>()

        intent?.let { it ->
            //if (it.action == Intent.ACTION_SEND || it.action == Intent.ACTION_SEND_MULTIPLE || it.action == Intent.ACTION_VIEW) {
                val callingPackage = getCallingPackage()
                val callingAppInfo = getActivity().getReferrer()?.toString() 
                val subject = it.getStringExtra(Intent.EXTRA_SUBJECT)
                val text = it.getStringExtra(Intent.EXTRA_TEXT)

                // 1. Handle EXTRA_STREAM (URIs for files/content)
                when (it.action) {
                    Intent.ACTION_SEND -> {
                        (it.getParcelableExtra<Uri>(Intent.EXTRA_STREAM))?.let { uri ->
                            sharedItems.add(createShareItemMap(uri, contentResolver.getType(uri), callingAppInfo, subject, text, "EXTRA_STREAM" ))
                        }
                    }
                    Intent.ACTION_SEND_MULTIPLE -> {
                        it.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)?.let { uris ->
                            for (uri in uris) {
                                sharedItems.add(createShareItemMap(uri, contentResolver.getType(uri), callingAppInfo, subject, text, "EXTRA_STREAM"))
                            }
                        }
                    }
                    Intent.ACTION_VIEW -> {
                        it.data?.let { uri ->
                            sharedItems.add(createShareItemMap(uri, contentResolver.getType(uri), callingAppInfo, subject, text, "ACTION_VIEW"))
                        }
                    }
                }

                // 2. Handle EXTRA_TEXT if no stream was found or if it's a pure text share
                if (text != null && !sharedItems.any { item -> item["type"] == "text" && item["value"] == text }) {
                    val isHandledAsUri = sharedItems.any { item ->
                        item["type"] == "file" && item["uri"] == text // Simple check for URL as text
                    }
                    if (!isHandledAsUri) {
                        sharedItems.add(mapOf(
                            "type" to "text",
                            "value" to text,
                            "mimeType" to (text.getMimeType() ?: "text/plain"),
                            "isDirectory" to false,
                            "subject" to subject,
                            "callingApp" to callingAppInfo,
                            "intentype" to "EXTRA_TEXT"
                        ))
                    }
                }

                // 3. Handle ClipData (often contains URIs, but can also contain text)
                it.clipData?.let { clipData ->
                    for (i in 0 until clipData.itemCount) {
                        val item = clipData.getItemAt(i)
                        item.uri?.let { uri ->
                            if (!sharedItems.any { existingItem -> existingItem["uri"] == uri.toString() }) {
                                var mimeType = item.coerceToText(this).toString().getMimeType() //?:contentResolver.getType(uri)
                                sharedItems.add(createShareItemMap(uri, mimeType, callingAppInfo, subject, text, "ClipData.uri"))
                            }
                        } ?: item.text?.let { clipText ->
                            if (!sharedItems.any { existingItem -> existingItem["type"] == "text" && existingItem["value"] == clipText.toString() }) {
                                sharedItems.add(mapOf(
                                    "type" to "text",
                                    "value" to clipText.toString(),
                                    "mimeType" to "text/plain",
                                    "isDirectory" to false,
                                    "subject" to subject,
                                    "callingApp" to callingAppInfo,
                                    "intentype" to "ClipData.text"
                                ))
                            }
                        }
                    }
                }
            //}
        }

        MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL)
            .invokeMethod("onIntent", sharedItems)


    }

    private fun createShareItemMap(uri: Uri, mimeType: String?, callingAppInfo: String?, subject: String?, text: String?, intentype: String? = null): Map<String, Any?> {
        var fileName: String? = null
        var fileSize: Long? = null
        var isDirectory = false

        val actualMimeType = mimeType ?: contentResolver.getType(uri)

        if (uri.scheme == "content") {
            contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    val sizeIndex = cursor.getColumnIndex(OpenableColumns.SIZE)

                    if (nameIndex != -1) {
                        fileName = cursor.getString(nameIndex)
                    }
                    if (sizeIndex != -1) {
                        fileSize = cursor.getLong(sizeIndex)
                    }
                }                
            }

        } else if (uri.scheme == "file") {
            try {
                val file = java.io.File(uri.path!!)
                fileName = file.name
                fileSize = file.length()
                isDirectory = file.isDirectory
            } catch (e: Exception) {
                //Log.e("MainActivity", "Error processing file URI: ${uri.path}", e)
            }
        }


        return mapOf(
            "type" to if (isDirectory) "directory" else "file",
            "uri" to uri.toString(),
            "fileName" to fileName,
            "mimeType" to actualMimeType,
            "fileSize" to fileSize,
            "isDirectory" to isDirectory,
            "subject" to subject,
            "value" to text,
            "callingApp" to callingAppInfo,
            "intentype" to intentype
        )
    }

}

fun String.getMimeType(): String? {
    return when {
        startsWith("http://") || startsWith("https://") -> "text/uri-list"
        else -> null
    }
}