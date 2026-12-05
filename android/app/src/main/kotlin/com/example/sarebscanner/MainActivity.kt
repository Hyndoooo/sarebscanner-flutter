package com.example.sarebscanner

import android.Manifest
import android.content.ContentUris
import android.content.ContentValues
import android.content.pm.PackageManager
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.plugin.common.MethodChannel
import io.flutter.embedding.android.FlutterActivity
import java.io.File

private const val DOWNLOADS_CHANNEL = "sarebscanner/downloads"
private const val WRITE_STORAGE_REQUEST = 4101

class MainActivity : FlutterActivity() {
    private var pendingDownload: PendingDownload? = null

    override fun configureFlutterEngine(
        flutterEngine: io.flutter.embedding.engine.FlutterEngine,
    ) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DOWNLOADS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "saveToDownloads") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val sourcePath = call.argument<String>("sourcePath")
            val fileName = call.argument<String>("fileName")
            val mimeType = call.argument<String>("mimeType")

            if (sourcePath.isNullOrBlank() || fileName.isNullOrBlank() ||
                mimeType.isNullOrBlank()
            ) {
                result.error("invalid_arguments", "Data file tidak lengkap.", null)
                return@setMethodCallHandler
            }

            val request = PendingDownload(sourcePath, fileName, mimeType, result)
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                pendingDownload = request
                requestPermissions(
                    arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                    WRITE_STORAGE_REQUEST,
                )
            } else {
                saveToDownloads(request)
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != WRITE_STORAGE_REQUEST) return

        val request = pendingDownload ?: return
        pendingDownload = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            saveToDownloads(request)
        } else {
            request.result.error(
                "storage_permission_denied",
                "Izin penyimpanan diperlukan untuk menyimpan file.",
                null,
            )
        }
    }

    private fun saveToDownloads(request: PendingDownload) {
        try {
            val source = File(request.sourcePath)
            if (!source.isFile) {
                throw IllegalStateException("File ekspor tidak ditemukan.")
            }

            val savedPath = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                saveWithMediaStore(source, request.fileName, request.mimeType)
            } else {
                saveWithLegacyStorage(source, request.fileName)
            }
            request.result.success(savedPath)
        } catch (error: Exception) {
            request.result.error(
                "save_failed",
                error.message ?: "File gagal disimpan ke folder Download.",
                null,
            )
        }
    }

    private fun saveWithMediaStore(
        source: File,
        fileName: String,
        mimeType: String,
    ): String {
        val resolver = contentResolver
        val collection = MediaStore.Downloads.getContentUri(
            MediaStore.VOLUME_EXTERNAL_PRIMARY,
        )
        val relativePath = Environment.DIRECTORY_DOWNLOADS + "/"
        val existing = resolver.query(
            collection,
            arrayOf(MediaStore.MediaColumns._ID),
            "${MediaStore.MediaColumns.DISPLAY_NAME} = ? AND " +
                "${MediaStore.MediaColumns.RELATIVE_PATH} = ?",
            arrayOf(fileName, relativePath),
            null,
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                ContentUris.withAppendedId(
                    collection,
                    cursor.getLong(0),
                )
            } else {
                null
            }
        }

        val uri = existing ?: resolver.insert(
            collection,
            ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            },
        ) ?: throw IllegalStateException("MediaStore menolak penyimpanan file.")

        try {
            resolver.openOutputStream(uri, "wt")?.use { output ->
                source.inputStream().use { input -> input.copyTo(output) }
            } ?: throw IllegalStateException("Output stream tidak tersedia.")

            if (existing == null) {
                resolver.update(
                    uri,
                    ContentValues().apply {
                        put(MediaStore.MediaColumns.IS_PENDING, 0)
                    },
                    null,
                    null,
                )
            }
            return uri.toString()
        } catch (error: Exception) {
            if (existing == null) resolver.delete(uri, null, null)
            throw error
        }
    }

    @Suppress("DEPRECATION")
    private fun saveWithLegacyStorage(source: File, fileName: String): String {
        val directory = Environment.getExternalStoragePublicDirectory(
            Environment.DIRECTORY_DOWNLOADS,
        )
        if (!directory.exists() && !directory.mkdirs()) {
            throw IllegalStateException("Folder Download tidak dapat dibuat.")
        }
        val destination = File(directory, fileName)
        source.inputStream().use { input ->
            destination.outputStream().use { output -> input.copyTo(output) }
        }
        return destination.absolutePath
    }

    private data class PendingDownload(
        val sourcePath: String,
        val fileName: String,
        val mimeType: String,
        val result: MethodChannel.Result,
    )
}
