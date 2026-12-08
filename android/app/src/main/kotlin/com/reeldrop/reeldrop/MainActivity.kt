package com.reeldrop.reeldrop

import android.content.ContentValues
import android.content.Intent
import android.webkit.CookieManager
import android.graphics.Bitmap
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore
import android.util.Size
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity() {
    private lateinit var channel: MethodChannel

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "reeldrop/android")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeSharedText" -> result.success(takeSharedText(intent))
                "facebookCookies" -> {
                    CookieManager.getInstance().flush()
                    result.success(CookieManager.getInstance().getCookie("https://www.facebook.com"))
                }
                "saveVideo" -> background(result) {
                    saveVideo(File(call.argument<String>("path")!!), call.argument<String>("name")!!)
                }
                "thumbnail" -> background(result) { thumbnail(Uri.parse(call.arguments as String)) }
                "delete" -> background(result) {
                    contentResolver.delete(Uri.parse(call.arguments as String), null, null)
                }
                "share" -> {
                    val send = Intent(Intent.ACTION_SEND).setType("video/mp4")
                        .putExtra(Intent.EXTRA_STREAM, Uri.parse(call.arguments as String))
                        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    startActivity(Intent.createChooser(send, null))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeSharedText(intent)?.let { channel.invokeMethod("sharedText", it) }
    }

    /** Lit le texte partagé une seule fois, et jamais à la réouverture depuis les applis récentes. */
    private fun takeSharedText(intent: Intent): String? {
        if (intent.action != Intent.ACTION_SEND) return null
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        return intent.getStringExtra(Intent.EXTRA_TEXT).also { intent.removeExtra(Intent.EXTRA_TEXT) }
    }

    private fun saveVideo(source: File, name: String): String {
        val values = ContentValues().apply {
            put(MediaStore.Video.Media.DISPLAY_NAME, name)
            put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
            put(MediaStore.Video.Media.RELATIVE_PATH, Environment.DIRECTORY_MOVIES + "/ReelDrop")
            put(MediaStore.Video.Media.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("La galerie a refusé la vidéo")
        try {
            contentResolver.openOutputStream(uri)!!.use { out -> source.inputStream().use { it.copyTo(out) } }
            contentResolver.update(
                uri, ContentValues().apply { put(MediaStore.Video.Media.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            contentResolver.delete(uri, null, null)
            throw e
        }
        return uri.toString()
    }

    private fun thumbnail(uri: Uri): ByteArray? = try {
        val bitmap = contentResolver.loadThumbnail(uri, Size(320, 320), null)
        ByteArrayOutputStream().also { bitmap.compress(Bitmap.CompressFormat.JPEG, 80, it) }.toByteArray()
    } catch (e: IOException) {
        null // vidéo supprimée depuis la galerie
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        Thread {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("android", e.message, null) }
            }
        }.start()
    }
}
