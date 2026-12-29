package krd.deng.app

import android.annotation.TargetApi
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import java.io.File
import java.io.IOException
import java.io.InputStream
import kotlin.math.max
import kotlin.math.roundToInt

/** Writes an upright, not too large copy of a photo, without its metadata. */
class PhotoReader(private val context: Context) {
    fun read(source: Uri, target: File) {
        val bitmap = if (Build.VERSION.SDK_INT >= 28) decode(source) else decodeOld(source)
        try {
            target.outputStream().use {
                // Only the pixels are written: no place, time or camera.
                if (!bitmap.compress(Bitmap.CompressFormat.JPEG, 93, it)) {
                    throw IOException("Could not write the photo")
                }
            }
        } finally {
            bitmap.recycle()
        }
    }

    /** ImageDecoder turns the photo upright by itself. */
    @TargetApi(28)
    private fun decode(source: Uri): Bitmap =
        ImageDecoder.decodeBitmap(
            ImageDecoder.createSource(context.contentResolver, source)
        ) { decoder, info, _ ->
            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            val scale = scaleFor(info.size.width, info.size.height)
            if (scale < 1) {
                decoder.setTargetSize(
                    max(1, (info.size.width * scale).roundToInt()),
                    max(1, (info.size.height * scale).roundToInt()),
                )
            }
        }

    private fun decodeOld(source: Uri): Bitmap {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        open(source).use { BitmapFactory.decodeStream(it, null, bounds) }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) throw IOException("Not a photo")
        // Halved while reading, as far as that goes; scaled for the rest.
        val options = BitmapFactory.Options()
        options.inSampleSize = 1
        while (max(bounds.outWidth, bounds.outHeight) / (options.inSampleSize * 2) >= LONGEST) {
            options.inSampleSize *= 2
        }
        val raw = open(source).use { BitmapFactory.decodeStream(it, null, options) }
            ?: throw IOException("Could not read the photo")
        val matrix = Matrix()
        val scale = scaleFor(raw.width, raw.height)
        matrix.postScale(scale, scale)
        when (orientation(source)) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.postScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.postRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.postRotate(270f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
        }
        if (matrix.isIdentity) return raw
        val upright = Bitmap.createBitmap(raw, 0, 0, raw.width, raw.height, matrix, true)
        if (upright !== raw) raw.recycle()
        return upright
    }

    private fun orientation(source: Uri): Int = try {
        open(source).use {
            ExifInterface(it).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        }
    } catch (e: IOException) {
        ExifInterface.ORIENTATION_NORMAL
    }

    private fun open(source: Uri): InputStream =
        context.contentResolver.openInputStream(source)
            ?: throw IOException("Could not open the photo")

    private fun scaleFor(width: Int, height: Int): Float =
        minOf(1f, LONGEST.toFloat() / max(width, height))

    private companion object {
        const val LONGEST = 2400
    }
}
