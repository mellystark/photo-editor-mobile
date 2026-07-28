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

    private data class RadialEffectSpec(
        val centerX: Double,
        val centerY: Double,
        val radius: Double,
        val radiusSquared: Double,
        val opacity: Double,
        val red: Int,
        val green: Int,
        val blue: Int,
    )

    private data class PixelEffectSpec(
        val brightnessOffset: Double,
        val contrastFactor: Double,
        val contrastOffset: Double,
        val saturationFactor: Double,
        val warmthRedFactor: Double,
        val warmthGreenFactor: Double,
        val warmthBlueFactor: Double,
        val fadeFactor: Double,
        val fadeOffset: Double,
        val sun: RadialEffectSpec?,
        val light: RadialEffectSpec?,
        val vignette: Double,
        val vignetteCenterX: Double,
        val vignetteCenterY: Double,
        val vignetteMaximum: Double,
    )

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
        val pixelEffects = buildPixelEffectSpec(
            recipe = recipe,
            projectId = projectId,
            width = outputWidth,
            height = outputHeight,
        )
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
            val intOutput = output.asIntBuffer()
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
                        val decodedWidth = decoded.width
                        val decodedHeight = decoded.height
                        val decodedPixels = IntArray(decodedWidth * decodedHeight)
                        decoded.getPixels(
                            decodedPixels,
                            0,
                            decodedWidth,
                            0,
                            0,
                            decodedWidth,
                            decodedHeight,
                        )

                        val origin = mapOutputToRaw(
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
                        )
                        val xProbe = when {
                            outputWidth <= 1 -> origin
                            left + 1 < outputWidth -> mapOutputToRaw(
                                left + 1,
                                top,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            )
                            else -> mapOutputToRaw(
                                left - 1,
                                top,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            )
                        }
                        val yProbe = when {
                            outputHeight <= 1 -> origin
                            top + 1 < outputHeight -> mapOutputToRaw(
                                left,
                                top + 1,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            )
                            else -> mapOutputToRaw(
                                left,
                                top - 1,
                                cropLeft,
                                cropTop,
                                turns,
                                exifWidth,
                                exifHeight,
                                orientation,
                                rawWidth,
                                rawHeight,
                            )
                        }
                        val stepXRawX = when {
                            outputWidth <= 1 -> 0
                            left + 1 < outputWidth -> xProbe.x - origin.x
                            else -> origin.x - xProbe.x
                        }
                        val stepXRawY = when {
                            outputWidth <= 1 -> 0
                            left + 1 < outputWidth -> xProbe.y - origin.y
                            else -> origin.y - xProbe.y
                        }
                        val stepYRawX = when {
                            outputHeight <= 1 -> 0
                            top + 1 < outputHeight -> yProbe.x - origin.x
                            else -> origin.x - yProbe.x
                        }
                        val stepYRawY = when {
                            outputHeight <= 1 -> 0
                            top + 1 < outputHeight -> yProbe.y - origin.y
                            else -> origin.y - yProbe.y
                        }

                        val pixels = IntArray(width * height)
                        for (localY in 0 until height) {
                            var sourceX = origin.x + localY * stepYRawX
                            var sourceY = origin.y + localY * stepYRawY
                            val outputY = top + localY
                            val rowOffset = localY * width

                            for (localX in 0 until width) {
                                val decodedX = sourceX - region.left
                                val decodedY = sourceY - region.top
                                var color = decodedPixels[
                                    decodedY * decodedWidth + decodedX
                                ]
                                color = applyPixelEffects(
                                    source = color,
                                    x = left + localX,
                                    y = outputY,
                                    spec = pixelEffects,
                                )
                                pixels[rowOffset + localX] = color
                                sourceX += stepXRawX
                                sourceY += stepXRawY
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

                        for (index in pixels.indices) {
                            val color = pixels[index]
                            pixels[index] = (Color.alpha(color) shl 24) or
                                (Color.blue(color) shl 16) or
                                (Color.green(color) shl 8) or
                                Color.red(color)
                        }
                        for (localY in 0 until height) {
                            intOutput.position(
                                (top + localY) * outputWidth + left,
                            )
                            intOutput.put(pixels, localY * width, width)
                        }
                        decoded.recycle()
                        tile.recycle()
                        completedTiles++
                        onProgress(completedTiles.toDouble() / totalTiles)
                    }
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

    private fun buildPixelEffectSpec(
        recipe: Recipe,
        projectId: String,
        width: Int,
        height: Int,
    ): PixelEffectSpec {
        val brightnessOffset =
            recipe.number("brightness").coerceIn(-1.0, 1.0) * 255
        val contrastFactor =
            1 + recipe.number("contrast").coerceIn(-1.0, 1.0)
        val contrastOffset = 128 * (1 - contrastFactor)
        val saturationFactor =
            1 + recipe.number("saturation").coerceIn(-1.0, 1.0)
        val warmth = recipe.number("warmth").coerceIn(-1.0, 1.0)
        val fade = recipe.number("fade").coerceIn(0.0, 1.0)
        val minimumEdge = min(width, height).toDouble()

        val sun = recipe.text("sunRayId")?.let { effectId ->
            val opacity = recipe.number("sunRayOpacity")
            if (opacity <= 0) {
                null
            } else {
                val variation = variationOffset(
                    stableSeed(projectId),
                    effectId,
                    recipe.integer("sunRayVariation"),
                )
                val radius = max(
                    1.0,
                    .9 * recipe.number("sunRayScale", 1.0) * minimumEdge,
                )
                RadialEffectSpec(
                    centerX = (
                        recipe.number("sunRayOffsetX", .5) + variation.first
                    ).coerceIn(0.0, 1.0) * width,
                    centerY = (
                        recipe.number("sunRayOffsetY", .5) + variation.second
                    ).coerceIn(0.0, 1.0) * height,
                    radius = radius,
                    radiusSquared = radius * radius,
                    opacity = opacity * .65,
                    red = 255,
                    green = 225,
                    blue = 150,
                )
            }
        }

        val light = recipe.text("lightLeakId")?.let { effectId ->
            val opacity = recipe.number("lightLeakOpacity")
            if (opacity <= 0) {
                null
            } else {
                val radius = max(
                    1.0,
                    .7 * recipe.number("lightLeakScale", 1.0) * minimumEdge,
                )
                RadialEffectSpec(
                    centerX = recipe.number("lightLeakOffsetX", .5) * width,
                    centerY = recipe.number("lightLeakOffsetY", .5) * height,
                    radius = radius,
                    radiusSquared = radius * radius,
                    opacity = opacity,
                    red = if (effectId == "magenta_edge") 220 else 255,
                    green = if (effectId == "white_flash") 245 else 90,
                    blue = if (effectId == "magenta_edge") 170 else 20,
                )
            }
        }

        val vignetteCenterX = width / 2.0
        val vignetteCenterY = height / 2.0

        return PixelEffectSpec(
            brightnessOffset = brightnessOffset,
            contrastFactor = contrastFactor,
            contrastOffset = contrastOffset,
            saturationFactor = saturationFactor,
            warmthRedFactor = 1 + .22 * warmth,
            warmthGreenFactor = 1 + .04 * warmth,
            warmthBlueFactor = 1 - .28 * warmth,
            fadeFactor = 1 - .28 * fade,
            fadeOffset = 255 * .11 * fade,
            sun = sun,
            light = light,
            vignette = recipe.number("vignetteAmount").coerceIn(0.0, 1.0),
            vignetteCenterX = vignetteCenterX,
            vignetteCenterY = vignetteCenterY,
            vignetteMaximum = sqrt(
                vignetteCenterX * vignetteCenterX +
                    vignetteCenterY * vignetteCenterY,
            ),
        )
    }

    private fun applyPixelEffects(
        source: Int,
        x: Int,
        y: Int,
        spec: PixelEffectSpec,
    ): Int {
        var red = Color.red(source).toDouble() + spec.brightnessOffset
        var green = Color.green(source).toDouble() + spec.brightnessOffset
        var blue = Color.blue(source).toDouble() + spec.brightnessOffset

        red = red * spec.contrastFactor + spec.contrastOffset
        green = green * spec.contrastFactor + spec.contrastOffset
        blue = blue * spec.contrastFactor + spec.contrastOffset

        val luminance = red * .2126 + green * .7152 + blue * .0722
        red = luminance + (red - luminance) * spec.saturationFactor
        green = luminance + (green - luminance) * spec.saturationFactor
        blue = luminance + (blue - luminance) * spec.saturationFactor

        red *= spec.warmthRedFactor
        green *= spec.warmthGreenFactor
        blue *= spec.warmthBlueFactor

        red = red * spec.fadeFactor + spec.fadeOffset
        green = green * spec.fadeFactor + spec.fadeOffset
        blue = blue * spec.fadeFactor + spec.fadeOffset

        spec.sun?.let { effect ->
            val deltaX = x - effect.centerX
            val deltaY = y - effect.centerY
            val distanceSquared = deltaX * deltaX + deltaY * deltaY
            if (distanceSquared < effect.radiusSquared) {
                val amount =
                    (1 - sqrt(distanceSquared) / effect.radius) * effect.opacity
                red = red * (1 - amount) + effect.red * amount
                green = green * (1 - amount) + effect.green * amount
                blue = blue * (1 - amount) + effect.blue * amount
            }
        }

        spec.light?.let { effect ->
            val deltaX = x - effect.centerX
            val deltaY = y - effect.centerY
            val distanceSquared = deltaX * deltaX + deltaY * deltaY
            if (distanceSquared < effect.radiusSquared) {
                val amount =
                    (1 - sqrt(distanceSquared) / effect.radius) * effect.opacity
                red = red * (1 - amount) + effect.red * amount
                green = green * (1 - amount) + effect.green * amount
                blue = blue * (1 - amount) + effect.blue * amount
            }
        }

        if (spec.vignette > 0) {
            val deltaX = x - spec.vignetteCenterX
            val deltaY = y - spec.vignetteCenterY
            val distance = sqrt(deltaX * deltaX + deltaY * deltaY)
            val amount = (
                max(0.0, distance / spec.vignetteMaximum - .35) / .65
            ) * spec.vignette * .85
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
