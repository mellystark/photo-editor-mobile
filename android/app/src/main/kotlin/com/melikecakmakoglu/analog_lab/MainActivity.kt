package com.melikecakmakoglu.analog_lab

import android.Manifest
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.StatFs
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.content.FileProvider
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {
    private val channelName = "analog_lab/media"
    private val storagePermissionRequest = 4201
    private var pendingGallerySave: PendingGallerySave? = null

    private data class PendingGallerySave(
        val path: String,
        val displayName: String,
        val mimeType: String,
        val result: MethodChannel.Result,
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "availableBytes" -> result.success(StatFs(cacheDir.path).availableBytes)
                    "saveToGallery" -> {
                        val path = call.argument<String>("path")!!
                        val displayName = call.argument<String>("displayName")!!
                        val mimeType = call.argument<String>("mimeType")!!
                        if (
                            Build.VERSION.SDK_INT <= Build.VERSION_CODES.P &&
                            ContextCompat.checkSelfPermission(
                                this,
                                Manifest.permission.WRITE_EXTERNAL_STORAGE,
                            ) != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingGallerySave = PendingGallerySave(
                                path,
                                displayName,
                                mimeType,
                                result,
                            )
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                                storagePermissionRequest,
                            )
                        } else {
                            result.success(saveToGallery(path, displayName, mimeType).toString())
                        }
                    }
                    "share" -> {
                        share(
                            call.argument<String>("path")!!,
                            call.argument<String>("mimeType")!!,
                        )
                        result.success(null)
                    }
                    "shareStored" -> {
                        shareStored(
                            call.argument<String>("path")!!,
                            call.argument<String>("mimeType")!!,
                        )
                        result.success(null)
                    }
                    "openGallery" -> {
                        openGallery(
                            call.argument<String>("uri"),
                            call.argument<String>("mimeType")!!,
                        )
                        result.success(null)
                    }
                    "openAppSettings" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.parse("package:$packageName"),
                            ),
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("MEDIA_ERROR", error.localizedMessage, null)
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != storagePermissionRequest) return
        val pending = pendingGallerySave ?: return
        pendingGallerySave = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            try {
                pending.result.success(
                    saveToGallery(
                        pending.path,
                        pending.displayName,
                        pending.mimeType,
                    ).toString(),
                )
            } catch (error: Exception) {
                pending.result.error("MEDIA_ERROR", error.localizedMessage, null)
            }
        } else {
            pending.result.error(
                "PERMISSION_DENIED",
                "Galeriye kaydetme izni reddedildi.",
                null,
            )
        }
    }

    private fun saveToGallery(path: String, displayName: String, mimeType: String): Uri {
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, displayName)
            put(MediaStore.Images.Media.MIME_TYPE, mimeType)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/Analog Lab")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
        }
        val uri = contentResolver.insert(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            values,
        ) ?: error("Galeri kaydı oluşturulamadı.")
        try {
            contentResolver.openOutputStream(uri)?.use { output ->
                FileInputStream(File(path)).use { input -> input.copyTo(output) }
            } ?: error("Galeri dosyası açılamadı.")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                contentResolver.update(uri, values, null, null)
            }
            return uri
        } catch (error: Exception) {
            contentResolver.delete(uri, null, null)
            throw error
        }
    }

    private fun share(path: String, mimeType: String) {
        val uri = FileProvider.getUriForFile(
            this,
            "$packageName.fileprovider",
            File(path),
        )
        startActivity(
            Intent.createChooser(
                Intent(Intent.ACTION_SEND).apply {
                    type = mimeType
                    putExtra(Intent.EXTRA_STREAM, uri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                },
                "Fotoğrafı paylaş",
            ),
        )
    }

    private fun shareStored(path: String, mimeType: String) {
        val uri = if (path.startsWith("content://")) {
            Uri.parse(path)
        } else {
            FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                File(path),
            )
        }
        startActivity(
            Intent.createChooser(
                Intent(Intent.ACTION_SEND).apply {
                    type = mimeType
                    putExtra(Intent.EXTRA_STREAM, uri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                },
                "Fotoğrafı paylaş",
            ),
        )
    }

    private fun openGallery(uriText: String?, mimeType: String) {
        val intent = Intent(Intent.ACTION_VIEW).apply {
            type = mimeType
            uriText?.let {
                data = Uri.parse(it)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
        }
        startActivity(intent)
    }
}
