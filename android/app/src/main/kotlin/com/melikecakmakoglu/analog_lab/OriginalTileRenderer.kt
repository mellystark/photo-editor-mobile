package com.melikecakmakoglu.analog_lab

import android.app.ActivityManager
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapRegionDecoder
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.os.Build
import android.os.StatFs
import androidx.exifinterface.media.ExifInterface
import java.io.File
import java.io.RandomAccessFile
import java.nio.ByteOrder
import java.util.concurrent.CancellationException
import kotlin.math.ceil
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

internal class OriginalTileRenderer(private val context: Context) {
    class InsufficientStorageException : Exception()

    data class Result(val width: Int, val height: Int)

    private data class Point(val x: Int, val y: Int)

    private class Recipe(private val values: Map<*, *>) {
        fun number(key: String, fallback: Double = 0.0): Double =
            (values[key] as? Number)?.toDouble() ?: fallback

        fun integer(key: String, fallback: Int = 0): Int =
            (values[key] as? Number)?.toInt() ?: fallback

        fun text(key: String): String? = values[key] as? String
        fun flag(key: String): Boolean = values[key] as? Boolean ?: false
    }

    @Suppress("DEPRECATION")
    fun render(
        sourcePath: String,
        outputPath: String,
        rawPath: String,
        recipeValues: Map<*, *>,
        projectId: String,
        format: String,
        jpegQuality: Int,
        isCancelled: () -> Boolean,
        onProgress: (Double) -> Unit,
    ): Result {
        check(Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            "Orijinal tile export Android 11 veya üzerini gerektirir."
        }
        val recipe = Recipe(recipeValues)
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(sourcePath, bounds)
        require(bounds.outWidth > 0 && bounds.outHeight > 0) {
            "Fotoğraf dosyası çözümlenemedi."
        }
        val rawWidth = bounds.outWidth
        val rawHeight = bounds.outHeight
        val orientation = ExifInterface(sourcePath).getAttributeInt(
            ExifInterface.TAG_ORIENTATION,
            ExifInterface.ORIENTATION_NORMAL,
        )
        val exifSwapsAxes = orientation in setOf(
            ExifInterface.ORIENTATION_TRANSPOSE,
            ExifInterface.ORIENTATION_ROTATE_90,
            ExifInterface.ORIENTATION_TRANSVERSE,
            ExifInterface.ORIENTATION_ROTATE_270,
        )
        val exifWidth = if (exifSwapsAxes) rawHeight else rawWidth
        val exifHeight = if (exifSwapsAxes) rawWidth else rawHeight
        val turns = ((recipe.integer("rotationQuarterTurns") % 4) + 4) % 4
        val rotatedWidth = if (turns % 2 == 1) exifHeight else exifWidth
        val rotatedHeight = if (turns % 2 == 1) exifWidth else exifHeight
        val cropLeft = floor(
            recipe.number("cropLeft").coerceIn(0.0, 1.0) * rotatedWidth,
        ).toInt().coerceIn(0, rotatedWidth - 1)
        val cropTop = floor(
            recipe.number("cropTop").coerceIn(0.0, 1.0) * rotatedHeight,
        ).toInt().coerceIn(0, rotatedHeight - 1)
        val cropRight = ceil(
            recipe.number("cropRight", 1.0).coerceIn(0.0, 1.0) * rotatedWidth,
        ).toInt().coerceIn(cropLeft + 1, rotatedWidth)
        val cropBottom = ceil(
            recipe.number("cropBottom", 1.0).coerceIn(0.0, 1.0) * rotatedHeight,
        ).toInt().coerceIn(cropTop + 1, rotatedHeight)
        val outputWidth = cropRight - cropLeft
        val outputHeight = cropBottom - cropTop
        val rawBytes = outputWidth.toLong() * outputHeight.toLong() * 4L
        require(rawBytes in 1..Int.MAX_VALUE.toLong()) {
            "Çıktı disk-backed yüzey sınırını aşıyor."
        }
        val memoryClass = (
            context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        ).memoryClass
        val tileSize = when {
            memoryClass < 192 -> 512
            memoryClass < 384 -> 1024
            else -> 2048
        }
        val regionDecoder = BitmapRegionDecoder.newInstance(sourcePath, false)
        val rawFile = File(rawPath)
        rawFile.parentFile?.mkdirs()
        val requiredBytes = rawBytes + File(sourcePath).length() + 64L * 1024 * 1024
        if (StatFs(rawFile.parentFile!!.path).availableBytes < requiredBytes) {
            throw InsufficientStorageException()
        }
        RandomAccessFile(rawFile, "rw").use { randomFile ->
            randomFile.setLength(rawBytes)
            val mappedOutput = randomFile.channel.map(
                java.nio.channels.FileChannel.MapMode.READ_WRITE,
                0,
                rawBytes,
            )
            val output = mappedOutput.order(ByteOrder.LITTLE_ENDIAN)
            val tilesAcross = ceil(outputWidth.toDouble() / tileSize).toInt()
            val tilesDown = ceil(outputHeight.toDouble() / tileSize).toInt()
            val totalTiles = tilesAcross * tilesDown
            var completedTiles = 0
            try {
                for (top in 0 until outputHeight step tileSize) {
                    for (left in 0 until outputWidth step tileSize) {
                        if (isCancelled()) throw CancellationException()
                        val width = min(tileSize, outputWidth - left)
                        val height = min(tileSize, outputHeight - top)
                        val rawCorners = listOf(
                            mapOutputToRaw(
                                left,
                                top,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            ),
                            mapOutputToRaw(
                                left + width - 1,
                                top,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            ),
                            mapOutputToRaw(
                                left,
                                top + height - 1,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            ),
                            mapOutputToRaw(
                                left + width - 1,
                                top + height - 1,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            ),
                        )
                        val region = Rect(
                            rawCorners.minOf { it.x }.coerceIn(0, rawWidth - 1),
                            rawCorners.minOf { it.y }.coerceIn(0, rawHeight - 1),
                            (rawCorners.maxOf { it.x } + 1).coerceIn(1, rawWidth),
                            (rawCorners.maxOf { it.y } + 1).coerceIn(1, rawHeight),
                        )
                        val decoded = regionDecoder.decodeRegion(
                            region,
                            BitmapFactory.Options().apply {
                                inPreferredConfig = Bitmap.Config.ARGB_8888
                            },
                        ) ?: error("Fotoğraf bölgesi çözümlenemedi.")
                        val tile = Bitmap.createBitmap(
                            width,
                            height,
                            Bitmap.Config.ARGB_8888,
                        )
                        val pixels = IntArray(width * height)
                        for (localY in 0 until height) {
                            for (localX in 0 until width) {
                                val source = mapOutputToRaw(
                                    left + localX,
                                    top + localY,
                                    cropLeft,
                                    cropTop,
                                    turns,
                                    exifWidth,
                                    exifHeight,
                                    orientation,
                                    rawWidth,
                                    rawHeight,
                                )
                                var color = decoded.getPixel(
                                    source.x - region.left,
                                    source.y - region.top,
                                )
                                color = applyPixelEffects(
                                    color,
                                    left + localX,
                                    top + localY,
                                    outputWidth,
                                    outputHeight,
                                    recipe,
                                    projectId,
                                )
                                pixels[localY * width + localX] = color
                            }
                        }
                        tile.setPixels(pixels, 0, width, 0, 0, width, height)
                        drawProceduralLayers(
                            tile,
                            left,
                            top,
                            outputWidth,
                            outputHeight,
                            recipe,
                            projectId,
                        )
                        tile.getPixels(pixels, 0, width, 0, 0, width, height)
                        for (localY in 0 until height) {
                            var offset =
                                ((top + localY) * outputWidth + left) * 4
                            for (localX in 0 until width) {
                                val color = pixels[localY * width + localX]
                                val rgba = (Color.alpha(color) shl 24) or
                                    (Color.blue(color) shl 16) or
                                    (Color.green(color) shl 8) or
                                    Color.red(color)
                                output.putInt(offset, rgba)
                                offset += 4
                            }
                        }
                        decoded.recycle()
                        tile.recycle()
                        completedTiles++
                        onProgress(completedTiles.toDouble() / totalTiles)
                    }
                    mappedOutput.force()
                }
            } finally {
                regionDecoder.recycle()
                mappedOutput.force()
            }
        }
        if (isCancelled()) throw CancellationException()
        val compressFormat = if (format == "png") 1 else 0
        val result = NativeTileEncoder.compress(
            rawPath,
            outputWidth,
            outputHeight,
            outputPath,
            compressFormat,
            jpegQuality,
        )
        check(result == 0) { "Native görüntü kodlayıcı hata kodu: $result" }
        rawFile.delete()
        return Result(outputWidth, outputHeight)
    }

    private fun mapOutputToRaw(
        outputX: Int,
        outputY: Int,
        cropLeft: Int,
        cropTop: Int,
        turns: Int,
        exifWidth: Int,
        exifHeight: Int,
        orientation: Int,
        rawWidth: Int,
        rawHeight: Int,
    ): Point {
        val rotatedX = cropLeft + outputX
        val rotatedY = cropTop + outputY
        val exifPoint = when (turns) {
            0 -> Point(rotatedX, rotatedY)
            1 -> Point(rotatedY, exifHeight - 1 - rotatedX)
            2 -> Point(exifWidth - 1 - rotatedX, exifHeight - 1 - rotatedY)
            else -> Point(exifWidth - 1 - rotatedY, rotatedX)
        }
        val raw = when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL ->
                Point(rawWidth - 1 - exifPoint.x, exifPoint.y)
            ExifInterface.ORIENTATION_ROTATE_180 ->
                Point(rawWidth - 1 - exifPoint.x, rawHeight - 1 - exifPoint.y)
            ExifInterface.ORIENTATION_FLIP_VERTICAL ->
                Point(exifPoint.x, rawHeight - 1 - exifPoint.y)
            ExifInterface.ORIENTATION_TRANSPOSE ->
                Point(exifPoint.y, exifPoint.x)
            ExifInterface.ORIENTATION_ROTATE_90 ->
                Point(exifPoint.y, rawHeight - 1 - exifPoint.x)
            ExifInterface.ORIENTATION_TRANSVERSE ->
                Point(rawWidth - 1 - exifPoint.y, rawHeight - 1 - exifPoint.x)
            ExifInterface.ORIENTATION_ROTATE_270 ->
                Point(rawWidth - 1 - exifPoint.y, exifPoint.x)
            else -> exifPoint
        }
        return Point(
            raw.x.coerceIn(0, rawWidth - 1),
            raw.y.coerceIn(0, rawHeight - 1),
        )
    }

    private fun applyPixelEffects(
        source: Int,
        x: Int,
        y: Int,
        width: Int,
        height: Int,
        recipe: Recipe,
        projectId: String,
    ): Int {
        var red = Color.red(source).toDouble()
        var green = Color.green(source).toDouble()
        var blue = Color.blue(source).toDouble()
        val brightness = recipe.number("brightness").coerceIn(-1.0, 1.0) * 255
        red += brightness
        green += brightness
        blue += brightness
        val contrast = 1 + recipe.number("contrast").coerceIn(-1.0, 1.0)
        red = red * contrast + 128 * (1 - contrast)
        green = green * contrast + 128 * (1 - contrast)
        blue = blue * contrast + 128 * (1 - contrast)
        val saturation = 1 + recipe.number("saturation").coerceIn(-1.0, 1.0)
        val luminance = red * .2126 + green * .7152 + blue * .0722
        red = luminance + (red - luminance) * saturation
        green = luminance + (green - luminance) * saturation
        blue = luminance + (blue - luminance) * saturation
        val warmth = recipe.number("warmth").coerceIn(-1.0, 1.0)
        red *= 1 + .22 * warmth
        green *= 1 + .04 * warmth
        blue *= 1 - .28 * warmth
        val fade = recipe.number("fade").coerceIn(0.0, 1.0)
        val fadeFactor = 1 - .28 * fade
        val fadeOffset = 255 * .11 * fade
        red = red * fadeFactor + fadeOffset
        green = green * fadeFactor + fadeOffset
        blue = blue * fadeFactor + fadeOffset

        fun overlay(
            centerX: Double,
            centerY: Double,
            radius: Double,
            opacity: Double,
            overlayRed: Int,
            overlayGreen: Int,
            overlayBlue: Int,
        ) {
            val distance = sqrt(
                (x - centerX) * (x - centerX) +
                    (y - centerY) * (y - centerY),
            )
            val amount = (
                1 - distance / max(1.0, radius)
            ).coerceIn(0.0, 1.0) * opacity
            red = red * (1 - amount) + overlayRed * amount
            green = green * (1 - amount) + overlayGreen * amount
            blue = blue * (1 - amount) + overlayBlue * amount
        }
        val minimumEdge = min(width, height).toDouble()
        recipe.text("sunRayId")?.let { effectId ->
            val variation = variationOffset(
                stableSeed(projectId),
                effectId,
                recipe.integer("sunRayVariation"),
            )
            overlay(
                (
                    recipe.number("sunRayOffsetX", .5) + variation.first
                ).coerceIn(0.0, 1.0) * width,
                (
                    recipe.number("sunRayOffsetY", .5) + variation.second
                ).coerceIn(0.0, 1.0) * height,
                .9 * recipe.number("sunRayScale", 1.0) * minimumEdge,
                recipe.number("sunRayOpacity") * .65,
                255,
                225,
                150,
            )
        }
        recipe.text("lightLeakId")?.let { effectId ->
            overlay(
                recipe.number("lightLeakOffsetX", .5) * width,
                recipe.number("lightLeakOffsetY", .5) * height,
                .7 * recipe.number("lightLeakScale", 1.0) * minimumEdge,
                recipe.number("lightLeakOpacity"),
                if (effectId == "magenta_edge") 220 else 255,
                if (effectId == "white_flash") 245 else 90,
                if (effectId == "magenta_edge") 170 else 20,
            )
        }
        val vignette = recipe.number("vignetteAmount")
        if (vignette > 0) {
            val centerX = width / 2.0
            val centerY = height / 2.0
            val maximum = sqrt(centerX * centerX + centerY * centerY)
            val distance = sqrt(
                (x - centerX) * (x - centerX) +
                    (y - centerY) * (y - centerY),
            )
            val amount = (
                max(0.0, distance / maximum - .35) / .65
            ) * vignette * .85
            red *= 1 - amount
            green *= 1 - amount
            blue *= 1 - amount
        }
        return Color.argb(
            Color.alpha(source),
            red.roundToInt().coerceIn(0, 255),
            green.roundToInt().coerceIn(0, 255),
            blue.roundToInt().coerceIn(0, 255),
        )
    }

    private fun drawProceduralLayers(
        tile: Bitmap,
        tileLeft: Int,
        tileTop: Int,
        outputWidth: Int,
        outputHeight: Int,
        recipe: Recipe,
        projectId: String,
    ) {
        val canvas = Canvas(tile)
        canvas.translate(-tileLeft.toFloat(), -tileTop.toFloat())
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val grainAmount = recipe.number("grainAmount")
        if (grainAmount > 0) {
            val seed = stableSeed("${stableSeed(projectId)}:grain:0")
            val count = (900 + grainAmount.coerceIn(0.0, 1.0) * 3600)
                .roundToInt()
            paint.strokeWidth = max(1, outputWidth / 1800).toFloat()
            for (index in 0 until count) {
                val x = (
                    coordinateNoise(seed, index, 11) * outputWidth
                ).toFloat()
                val y = (
                    coordinateNoise(seed, index, 29) * outputHeight
                ).toFloat()
                val light = coordinateNoise(seed, index, 47) >= .5
                paint.color = if (light) {
                    Color.argb(
                        (28 * grainAmount).roundToInt(),
                        255,
                        255,
                        255,
                    )
                } else {
                    Color.argb((40 * grainAmount).roundToInt(), 0, 0, 0)
                }
                canvas.drawPoint(x, y, paint)
            }
        }
        val dustOpacity = recipe.number("dustOpacity")
        recipe.text("dustId")?.let { effectId ->
            val count = (40 + dustOpacity.coerceIn(0.0, 1.0) * 260)
                .roundToInt()
            val seed = stableSeed(
                "${stableSeed(projectId)}:$effectId:${recipe.integer("dustVariation")}",
            )
            val angle = Math.toRadians(recipe.number("dustRotation"))
            val scale = recipe.number("dustScale", 1.0)
            val centerX = recipe.number("dustOffsetX", .5) * outputWidth
            val centerY = recipe.number("dustOffsetY", .5) * outputHeight
            paint.color = Color.argb(
                (180 * dustOpacity).roundToInt().coerceIn(0, 255),
                if (effectId == "dark_particles") 35 else 235,
                if (effectId == "dark_particles") 32 else 225,
                if (effectId == "dark_particles") 28 else 205,
            )
            for (index in 0 until count) {
                val baseX = coordinateNoise(seed, index, 11) * outputWidth
                val baseY = coordinateNoise(seed, index, 29) * outputHeight
                val dx = (baseX - outputWidth / 2) * scale
                val dy = (baseY - outputHeight / 2) * scale
                val x = centerX + dx * cos(angle) - dy * sin(angle)
                val y = centerY + dx * sin(angle) + dy * cos(angle)
                val radius = 1f + (
                    coordinateNoise(seed, index, 47) *
                        max(2, outputWidth / 700 + 1)
                ).toFloat()
                canvas.drawCircle(x.toFloat(), y.toFloat(), radius, paint)
            }
        }
        val scratchOpacity = recipe.number("scratchOpacity")
        recipe.text("scratchId")?.let { effectId ->
            val seed = stableSeed(
                "${stableSeed(projectId)}:$effectId:" +
                    recipe.integer("scratchVariation"),
            )
            val count = (3 + scratchOpacity * 18).roundToInt()
            val rotation = recipe.number("scratchRotation")
            val scale = recipe.number("scratchScale", 1.0)
            val centerX = recipe.number("scratchOffsetX", .5) * outputWidth
            val centerY = recipe.number("scratchOffsetY", .5) * outputHeight
            paint.color = Color.argb(
                (150 * scratchOpacity).roundToInt().coerceIn(0, 255),
                245,
                235,
                215,
            )
            paint.strokeWidth = max(1, outputWidth / 1400).toFloat()
            canvas.save()
            canvas.rotate(rotation.toFloat(), centerX.toFloat(), centerY.toFloat())
            for (index in 0 until count) {
                val baseX = (
                    coordinateNoise(seed, index, 71) * outputWidth
                )
                val baseY1 = (
                    coordinateNoise(seed, index, 89) * outputHeight / 3
                )
                val baseY2 = (
                    outputHeight -
                        coordinateNoise(seed, index, 107) * outputHeight / 3
                )
                val x1 = centerX + (baseX - outputWidth / 2) * scale
                val y1 = centerY + (baseY1 - outputHeight / 2) * scale
                val x2 = centerX + (baseX - 3 - outputWidth / 2) * scale
                val y2 = centerY + (baseY2 - outputHeight / 2) * scale
                canvas.drawLine(
                    x1.toFloat(),
                    y1.toFloat(),
                    x2.toFloat(),
                    y2.toFloat(),
                    paint,
                )
            }
            canvas.restore()
        }
        val frameOpacity = recipe.number("frameOpacity")
        recipe.text("frameId")?.let { frameId ->
            if (frameOpacity > 0) {
                val thickness = max(
                    2,
                    (min(outputWidth, outputHeight) * .035).roundToInt(),
                )
                val dark = frameId == "black_film" || frameId == "classic_black"
                paint.color = if (dark) {
                    Color.argb((255 * frameOpacity).roundToInt(), 8, 8, 8)
                } else {
                    Color.argb((255 * frameOpacity).roundToInt(), 247, 245, 239)
                }
                canvas.drawRect(
                    0f,
                    0f,
                    outputWidth.toFloat(),
                    thickness.toFloat(),
                    paint,
                )
                val bottomThickness = if (frameId.contains("polaroid")) {
                    thickness * 4
                } else {
                    thickness
                }
                canvas.drawRect(
                    0f,
                    (outputHeight - bottomThickness).toFloat(),
                    outputWidth.toFloat(),
                    outputHeight.toFloat(),
                    paint,
                )
                canvas.drawRect(
                    0f,
                    0f,
                    thickness.toFloat(),
                    outputHeight.toFloat(),
                    paint,
                )
                canvas.drawRect(
                    (outputWidth - thickness).toFloat(),
                    0f,
                    outputWidth.toFloat(),
                    outputHeight.toFloat(),
                    paint,
                )
            }
        }
        val dateText = recipe.text("dateText")?.trim().orEmpty()
        if (recipe.flag("dateEnabled") && dateText.isNotEmpty()) {
            paint.color = Color.rgb(255, 140, 33)
            paint.textSize = if (min(outputWidth, outputHeight) < 600) 24f else 48f
            paint.typeface = android.graphics.Typeface.MONOSPACE
            val textWidth = paint.measureText(dateText)
            val metrics = paint.fontMetrics
            val textHeight = metrics.descent - metrics.ascent
            val x = (
                recipe.number("datePositionX", .78) * outputWidth - textWidth / 2
            ).coerceIn(4.0, max(4.0, outputWidth - textWidth - 4.0))
            val top = (
                recipe.number("datePositionY", .86) * outputHeight -
                    textHeight / 2
            ).coerceIn(4.0, max(4.0, outputHeight - textHeight - 4.0))
            canvas.drawText(
                dateText.take(24),
                x.toFloat(),
                (top - metrics.ascent).toFloat(),
                paint,
            )
        }
    }

    private fun stableSeed(value: String): Int {
        var hash = 0x811c9dc5.toInt()
        for (character in value) {
            hash = hash xor character.code
            hash = (hash.toLong() * 0x01000193L).toInt() and 0x7fffffff
        }
        return hash
    }

    private fun coordinateNoise(seed: Int, x: Int, y: Int): Double {
        var value = seed xor (x * 0x1f123bb5) xor (y * 0x5f356495)
        value = value xor (value ushr 16)
        value *= 0x45d9f3b
        value = value xor (value ushr 16)
        return (value and 0x7fffffff).toDouble() / 0x7fffffff
    }

    private fun variationOffset(
        baseSeed: Int,
        effectId: String,
        variation: Int,
    ): Pair<Double, Double> {
        val seed = stableSeed("$baseSeed:$effectId:$variation")
        return Pair(
            (coordinateNoise(seed, 1, 7) * 2 - 1) * .04,
            (coordinateNoise(seed, 3, 11) * 2 - 1) * .04,
        )
    }
}
