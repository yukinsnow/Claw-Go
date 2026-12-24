package io.github.yukinsnow.clawgo

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.InputStream
import java.util.UUID
import java.util.concurrent.Executors

/** Its own class: another plugin already declares the plain [FileProvider]. */
class ClawFileProvider : FileProvider()

/** `claw/files` and `claw/media`: open and save what a conversation delivered. */
class ClawFiles(private val activity: Activity, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val io = Executors.newSingleThreadExecutor()

    init {
        for (name in listOf("claw/files", "claw/media")) MethodChannel(messenger, name).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val name = File(call.argument<String>("name") ?: "").name.ifEmpty { "file" }
        when (call.method) {
            "open" -> work(result) {
                val shared = share(File(call.argument<String>("path")!!), name)
                activity.runOnUiThread { view(shared, name, result) }
            }
            "save" -> work(result) {
                val path = "${Environment.DIRECTORY_DOWNLOADS}/$FOLDER"
                val saved = File(call.argument<String>("path")!!).inputStream().use {
                    insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, path, name, it)
                }
                reply(result, "$path/$saved")
            }
            "saveImage" -> work(result) {
                val path = "${Environment.DIRECTORY_PICTURES}/$FOLDER"
                val saved = call.argument<ByteArray>("bytes")!!.inputStream().use {
                    insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, path, name, it)
                }
                reply(result, "$path/$saved")
            }
            "openSettings" -> {
                activity.startActivity(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", activity.packageName, null)),
                )
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun work(result: MethodChannel.Result, block: () -> Unit) = io.execute {
        try {
            block()
        } catch (e: Exception) {
            activity.runOnUiThread { result.error("failed", e.message, null) }
        }
    }

    private fun reply(result: MethodChannel.Result, value: Any?) = activity.runOnUiThread { result.success(value) }

    private fun mime(name: String) =
        MimeTypeMap.getSingleton().getMimeTypeFromExtension(name.substringAfterLast('.', "").lowercase())
            ?: "application/octet-stream"

    /** The cache stores files under hashed names; other apps go by the extension. */
    private fun share(source: File, name: String): Uri {
        val root = File(activity.cacheDir, "open")
        root.listFiles()?.filter { System.currentTimeMillis() - it.lastModified() > DAY }?.forEach { it.deleteRecursively() }
        val copy = File(File(root, UUID.randomUUID().toString()).apply { mkdirs() }, name)
        source.copyTo(copy)
        return FileProvider.getUriForFile(activity, "${activity.packageName}.files", copy)
    }

    private fun view(uri: Uri, name: String, result: MethodChannel.Result) {
        try {
            activity.startActivity(
                Intent(Intent.ACTION_VIEW).setDataAndType(uri, mime(name)).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
            )
        } catch (_: ActivityNotFoundException) {
            val send = Intent(Intent.ACTION_SEND).setType(mime(name)).putExtra(Intent.EXTRA_STREAM, uri)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            activity.startActivity(Intent.createChooser(send, name))
        }
        result.success(null)
    }

    /** MediaStore needs no storage permission. Returns the name it settled on: a taken one gets a number. */
    private fun insert(collection: Uri, path: String, name: String, data: InputStream): String {
        val resolver = activity.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mime(name))
            put(MediaStore.MediaColumns.RELATIVE_PATH, path)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = resolver.insert(collection, values) ?: error("MediaStore refused $name")
        try {
            resolver.openOutputStream(uri)!!.use { data.copyTo(it) }
            resolver.update(uri, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null)
            return resolver.query(uri, arrayOf(MediaStore.MediaColumns.DISPLAY_NAME), null, null, null)
                ?.use { if (it.moveToFirst()) it.getString(0) else null } ?: name
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }

    private companion object {
        const val FOLDER = "Claw-Go"
        const val DAY = 86_400_000L
    }
}
