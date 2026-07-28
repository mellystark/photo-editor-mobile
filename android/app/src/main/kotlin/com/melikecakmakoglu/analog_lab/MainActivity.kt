package com.melikecakmakoglu.analog_lab

import android.Manifest
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.net.Uri
import android.os.Build
import android.os.StatFs
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.content.FileProvider
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.exifinterface.media.ExifInterface
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.util.concurrent.Executors
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CancellationException

class MainActivity : FlutterActivity() {
    private val channelName = "analog_lab/media"
    private val storagePermissionRequest = 4201
    private var pendingGallerySave: PendingGallerySave? = null
    private val exportExecutor = Executors.newSingleThreadExecutor()
    private val cancelledExports = ConcurrentHashMap.newKeySet<String>()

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
                    "prepareExportSource" -> {
                        val sourcePath = call.argument<String>("sourcePath")!!
                        val requestId = call.argument<String>("requestId")!!
                        val maxLongEdge = call.argument<Int>("maxLongEdge")!!
                        val quarterTurns = call.argument<Int>("quarterTurns") ?: 0
                        val cropLeft = call.argument<Double>("cropLeft") ?: 0.0
                        val cropTop = call.argument<Double>("cropTop") ?: 0.0
                        val cropRight = call.argument<Double>("cropRight") ?: 1.0
                        val cropBottom = call.argument<Double>("cropBottom") ?: 1.0
                        exportExecutor.execute {
                            try {
                                val prepared = prepareExportSource(
                                    sourcePath,
                                    maxLongEdge,
                                    quarterTurns,
                                    cropLeft,
                                    cropTop,
                                    cropRight,
                                    cropBottom,
                                    { cancelledExports.contains(requestId) },
                                )
                                cancelledExports.remove(requestId)
                                runOnUiThread { result.success(prepared) }
                            } catch (error: CancellationException) {
                                cancelledExports.remove(requestId)
                                runOnUiThread {
                                    result.error("CANCELLED", "Dışa aktarma iptal edildi.", null)
                                }
                            } catch (error: OutOfMemoryError) {
                                cancelledExports.remove(requestId)
                                runOnUiThread {
                                    result.error(
                                        "OUT_OF_MEMORY",
                                        "Fotoğraf bu cihazın bellek sınırını aşıyor.",
                                        null,
                                    )
                                }
                            } catch (error: Exception) {
                                cancelledExports.remove(requestId)
                                runOnUiThread {
                                    result.error(
                                        "DECODE_ERROR",
                                        error.localizedMessage,
                                        null,
                                    )
                                }
                            }
                        }
                    }
                    "renderOriginalExport" -> {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
                            result.error(
                                "NATIVE_RENDER_UNAVAILABLE",
                                "Orijinal tile export Android 11 veya üzerini gerektirir.",
                                null,
                            )
                            return@setMethodCallHandler
                        }
                        val sourcePath = call.argument<String>("sourcePath")!!
                        val outputPath = call.argument<String>("outputPath")!!
                        val requestId = call.argument<String>("requestId")!!
                        val projectId = call.argument<String>("projectId")!!
                        val format = call.argument<String>("format")!!
                        val jpegQuality = call.argument<Int>("jpegQuality")!!
                        val recipe = call.argument<Map<*, *>>("recipe")!!
                        val rawFile = File("$outputPath.rgba.tmp")
                        exportExecutor.execute {
                            try {
                                val rendered = OriginalTileRenderer(this).render(
                                    sourcePath = sourcePath,
                                    outputPath = outputPath,
                                    rawPath = rawFile.absolutePath,
                                    recipeValues = recipe,
                                    projectId = projectId,
                                    format = format,
                                    jpegQuality = jpegQuality,
                                    isCancelled = {
                                        cancelledExports.contains(requestId)
                                    },
                                    onProgress = {},
                                )
                                cancelledExports.remove(requestId)
                                runOnUiThread {
                                    result.success(
                                        mapOf(
                                            "width" to rendered.width,
                                            "height" to rendered.height,
                                        ),
                                    )
                                }
                            } catch (error: CancellationException) {
                                cancelledExports.remove(requestId)
                                File(outputPath).delete()
                                runOnUiThread {
                                    result.error(
                                        "CANCELLED",
                                        "Dışa aktarma iptal edildi.",
                                        null,
                                    )
                                }
                            } catch (error: OutOfMemoryError) {
                                cancelledExports.remove(requestId)
                                File(outputPath).delete()
                                runOnUiThread {
                                    result.error(
                                        "OUT_OF_MEMORY",
                                        "Fotoğraf bu cihazın bellek sınırını aşıyor.",
                                        null,
                                    )
                                }
                            } catch (error: OriginalTileRenderer.InsufficientStorageException) {
                                cancelledExports.remove(requestId)
                                File(outputPath).delete()
                                runOnUiThread {
                                    result.error(
                                        "NO_SPACE",
                                        "Cihazda dışa aktarma için yeterli boş alan yok.",
                                        null,
                                    )
                                }
                            } catch (error: Exception) {
                                cancelledExports.remove(requestId)
                                File(outputPath).delete()
                                runOnUiThread {
                                    result.error(
                                        "NATIVE_RENDER_ERROR",
                                        error.localizedMessage,
                                        null,
                                    )
                                }
                            } finally {
                                rawFile.delete()
                            }
                        }
                    }
                    "cancelExport" -> {
                        cancelledExports.add(call.argument<String>("requestId")!!)
                        result.success(null)
                    }
                    "applyExportMetadata" -> {
                        try {
                            applyExportMetadata(
                                call.argument<String>("sourcePath")!!,
                                call.argument<String>("outputPath")!!,
                                call.argument<Boolean>("preserveCaptureDate") ?: true,
                                call.argument<Boolean>("removeLocationMetadata") ?: true,
                            )
                            result.success(null)
                        } catch (error: Exception) {
                            result.error("METADATA_ERROR", error.localizedMessage, null)
                        }
                    }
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
                    "sendFeedback" -> {
                        sendFeedback(
                            call.argument<String>("subject")!!,
                            call.argument<String>("body")!!,
                        )
                        result.success(null)
                    }
                    "openStoreListing" -> {
                        openStoreListing(
                            call.argument<String>("marketUri")!!,
                            call.argument<String>("webUrl")!!,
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

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        exportExecutor.shutdownNow()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun prepareExportSource(
        sourcePath: String,
        maxLongEdge: Int,
        quarterTurns: Int,
        cropLeft: Double,
        cropTop: Double,
        cropRight: Double,
        cropBottom: Double,
        isCancelled: () -> Boolean,
    ): Map<String, Any> {
        if (isCancelled()) throw CancellationException()
        require(maxLongEdge in 256..8192) { "Geçersiz hedef çözünürlük." }
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(sourcePath, bounds)
        require(bounds.outWidth > 0 && bounds.outHeight > 0) {
            "Fotoğraf dosyası çözümlenemedi."
        }

        val cropFraction = minOf(
            (cropRight - cropLeft).coerceIn(0.02, 1.0),
            (cropBottom - cropTop).coerceIn(0.02, 1.0),
        )
        val requiredDecodedEdge = (maxLongEdge / cropFraction).toInt()
            .coerceAtMost(8192)
        var sampleSize = 1
        while (
            maxOf(bounds.outWidth, bounds.outHeight) / (sampleSize * 2) >=
            requiredDecodedEdge
        ) {
            sampleSize *= 2
        }

        val options = BitmapFactory.Options().apply {
            inSampleSize = sampleSize
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        var working = BitmapFactory.decodeFile(sourcePath, options)
            ?: error("Fotoğraf dosyası çözümlenemedi.")
        if (isCancelled()) {
            working.recycle()
            throw CancellationException()
        }

        fun replace(next: Bitmap) {
            if (next !== working && !working.isRecycled) working.recycle()
            working = next
        }

        val exif = ExifInterface(sourcePath)
        val exifMatrix = Matrix()
        when (
            exif.getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        ) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> exifMatrix.setScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> exifMatrix.setRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> exifMatrix.setScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                exifMatrix.setRotate(90f)
                exifMatrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> exifMatrix.setRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                exifMatrix.setRotate(-90f)
                exifMatrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> exifMatrix.setRotate(-90f)
        }
        if (!exifMatrix.isIdentity) {
            replace(
                Bitmap.createBitmap(
                    working,
                    0,
                    0,
                    working.width,
                    working.height,
                    exifMatrix,
                    true,
                ),
            )
        }
        if (isCancelled()) {
            working.recycle()
            throw CancellationException()
        }

        val normalizedTurns = ((quarterTurns % 4) + 4) % 4
        if (normalizedTurns != 0) {
            replace(
                Bitmap.createBitmap(
                    working,
                    0,
                    0,
                    working.width,
                    working.height,
                    Matrix().apply { setRotate(normalizedTurns * 90f) },
                    true,
                ),
            )
        }

        val left = (cropLeft.coerceIn(0.0, 1.0) * working.width)
            .toInt()
            .coerceIn(0, working.width - 1)
        val top = (cropTop.coerceIn(0.0, 1.0) * working.height)
            .toInt()
            .coerceIn(0, working.height - 1)
        val right = kotlin.math.ceil(
            cropRight.coerceIn(0.0, 1.0) * working.width,
        ).toInt().coerceIn(left + 1, working.width)
        val bottom = kotlin.math.ceil(
            cropBottom.coerceIn(0.0, 1.0) * working.height,
        ).toInt().coerceIn(top + 1, working.height)
        replace(Bitmap.createBitmap(working, left, top, right - left, bottom - top))
        if (isCancelled()) {
            working.recycle()
            throw CancellationException()
        }

        val longEdge = maxOf(working.width, working.height)
        if (longEdge > maxLongEdge) {
            val scale = maxLongEdge.toDouble() / longEdge
            val width = (working.width * scale).toInt().coerceAtLeast(1)
            val height = (working.height * scale).toInt().coerceAtLeast(1)
            replace(Bitmap.createScaledBitmap(working, width, height, true))
        }

        val output = File.createTempFile("analog_lab_prepared_", ".png", cacheDir)
        try {
            FileOutputStream(output).use { stream ->
                check(working.compress(Bitmap.CompressFormat.PNG, 100, stream)) {
                    "Hazırlanan fotoğraf kodlanamadı."
                }
            }
            return mapOf(
                "path" to output.absolutePath,
                "width" to working.width,
                "height" to working.height,
                "sampleSize" to sampleSize,
            )
        } finally {
            if (!working.isRecycled) working.recycle()
        }
    }

    private fun applyExportMetadata(
        sourcePath: String,
        outputPath: String,
        preserveCaptureDate: Boolean,
        removeLocationMetadata: Boolean,
    ) {
        val source = ExifInterface(sourcePath)
        val output = ExifInterface(outputPath)
        val dateTags = arrayOf(
            ExifInterface.TAG_DATETIME,
            ExifInterface.TAG_DATETIME_ORIGINAL,
            ExifInterface.TAG_DATETIME_DIGITIZED,
            ExifInterface.TAG_OFFSET_TIME,
            ExifInterface.TAG_OFFSET_TIME_ORIGINAL,
            ExifInterface.TAG_OFFSET_TIME_DIGITIZED,
            ExifInterface.TAG_SUBSEC_TIME,
            ExifInterface.TAG_SUBSEC_TIME_ORIGINAL,
            ExifInterface.TAG_SUBSEC_TIME_DIGITIZED,
        )
        for (tag in dateTags) {
            output.setAttribute(
                tag,
                if (preserveCaptureDate) source.getAttribute(tag) else null,
            )
        }

        val gpsTags = arrayOf(
            ExifInterface.TAG_GPS_LATITUDE,
            ExifInterface.TAG_GPS_LATITUDE_REF,
            ExifInterface.TAG_GPS_LONGITUDE,
            ExifInterface.TAG_GPS_LONGITUDE_REF,
            ExifInterface.TAG_GPS_ALTITUDE,
            ExifInterface.TAG_GPS_ALTITUDE_REF,
            ExifInterface.TAG_GPS_TIMESTAMP,
            ExifInterface.TAG_GPS_DATESTAMP,
            ExifInterface.TAG_GPS_PROCESSING_METHOD,
            ExifInterface.TAG_GPS_AREA_INFORMATION,
        )
        for (tag in gpsTags) output.setAttribute(tag, null)
        if (!removeLocationMetadata) {
            source.latLong?.let { coordinates ->
                output.setLatLong(coordinates[0], coordinates[1])
            }
            val altitude = source.getAltitude(Double.NaN)
            if (!altitude.isNaN()) output.setAltitude(altitude)
        }
        output.saveAttributes()
    }

    private fun sendFeedback(subject: String, body: String) {
        val intent = Intent(Intent.ACTION_SENDTO).apply {
            data = Uri.parse("mailto:")
            putExtra(Intent.EXTRA_SUBJECT, subject)
            putExtra(Intent.EXTRA_TEXT, body)
        }
        startActivity(Intent.createChooser(intent, "Geri bildirim gönder"))
    }

    private fun openStoreListing(marketUri: String, webUrl: String) {
        val market = Intent(
            Intent.ACTION_VIEW,
            Uri.parse(marketUri),
        ).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_DOCUMENT)
        }
        try {
            startActivity(market)
        } catch (_: android.content.ActivityNotFoundException) {
            startActivity(
                Intent(
                    Intent.ACTION_VIEW,
                    Uri.parse(webUrl),
                ),
            )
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
