package krd.deng.app

import android.content.Context
import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.net.Uri
import java.io.BufferedOutputStream
import java.io.File
import java.io.IOException
import java.io.OutputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.PI
import kotlin.math.ceil
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin

/** Turns any audio the phone can play into 16 kHz mono 16-bit samples. */
class AudioDecoder(private val context: Context) {
    fun decode(source: Uri, target: File) {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        try {
            val opened = context.contentResolver.openAssetFileDescriptor(source, "r")
                ?: throw IOException("Could not open the file")
            opened.use {
                if (it.declaredLength < 0) extractor.setDataSource(it.fileDescriptor)
                else extractor.setDataSource(it.fileDescriptor, it.startOffset, it.declaredLength)
            }
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)!!.startsWith("audio/")
            } ?: throw IOException("No audio in this file")
            extractor.selectTrack(track)
            val format = extractor.getTrackFormat(track)
            codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            codec.configure(format, null, null, 0)
            codec.start()
            BufferedOutputStream(target.outputStream(), 1 shl 16).use { run(extractor, codec, it) }
        } finally {
            codec?.release()
            extractor.release()
        }
    }

    private fun run(extractor: MediaExtractor, codec: MediaCodec, out: OutputStream) {
        val info = MediaCodec.BufferInfo()
        var resampler: Resampler? = null
        var channels = 1
        var float = false
        var inputEnded = false
        while (true) {
            if (!inputEnded) {
                val index = codec.dequeueInputBuffer(TIMEOUT)
                if (index >= 0) {
                    val size = extractor.readSampleData(codec.getInputBuffer(index)!!, 0)
                    if (size < 0) {
                        codec.queueInputBuffer(index, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                        inputEnded = true
                    } else {
                        codec.queueInputBuffer(index, 0, size, extractor.sampleTime, 0)
                        extractor.advance()
                    }
                }
            }
            val index = codec.dequeueOutputBuffer(info, TIMEOUT)
            if (index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                // Only this format is right: the file's own may name another rate.
                val format = codec.outputFormat
                channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                float = format.containsKey(MediaFormat.KEY_PCM_ENCODING) &&
                    format.getInteger(MediaFormat.KEY_PCM_ENCODING) == AudioFormat.ENCODING_PCM_FLOAT
                val rate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                if (resampler?.rate != rate) {
                    resampler?.finish()
                    resampler = Resampler(rate, out)
                }
            }
            if (index < 0) continue
            val buffer = codec.getOutputBuffer(index)!!
            buffer.position(info.offset)
            buffer.limit(info.offset + info.size)
            if (info.size > 0) resampler!!.add(mono(buffer.order(ByteOrder.nativeOrder()), channels, float))
            codec.releaseOutputBuffer(index, false)
            if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) break
        }
        resampler?.finish()
    }

    private fun mono(buffer: ByteBuffer, channels: Int, float: Boolean): FloatArray {
        val floats = if (float) buffer.asFloatBuffer() else null
        val shorts = if (float) null else buffer.asShortBuffer()
        val frames = (floats?.remaining() ?: shorts!!.remaining()) / channels
        return FloatArray(frames) { frame ->
            var sum = 0f
            for (c in 0 until channels) {
                val at = frame * channels + c
                sum += floats?.get(at) ?: (shorts!!.get(at) / 32768f)
            }
            sum / channels
        }
    }

    private companion object {
        const val TIMEOUT = 5_000L
    }
}

/** Converts to 16 kHz with a windowed-sinc filter, so high tones don't fold into speech. */
private class Resampler(val rate: Int, private val out: OutputStream) {
    // Each output sample falls on one of `phases` positions between input samples.
    private val divisor = gcd(rate, TARGET)
    private val phases = TARGET / divisor
    private val step = rate / divisor
    private val cutoff = min(1.0, TARGET.toDouble() / rate) * .95
    private val reach = ceil(LOBES / cutoff).toInt()
    private val taps = Array(phases) { phase ->
        val raw = DoubleArray(2 * reach) { tap ->
            val x = tap - reach + 1 - phase.toDouble() / phases
            val window = if (x > -reach && x < reach) .5 + .5 * cos(PI * x / reach) else 0.0
            val angle = PI * x * cutoff
            window * if (x == 0.0) 1.0 else sin(angle) / angle
        }
        val sum = raw.sum()
        FloatArray(raw.size) { (raw[it] / sum).toFloat() }
    }

    // Starts with silence, so that the first sample has a full window.
    private var held = FloatArray(reach - 1)
    private var position = 0
    private var phase = 0

    fun add(samples: FloatArray) {
        val input = held + samples
        val bytes = ByteBuffer.allocate(2 * (input.size.toLong() * TARGET / rate + 2).toInt())
            .order(ByteOrder.LITTLE_ENDIAN)
        while (position + 2 * reach <= input.size) {
            val filter = taps[phase]
            var sum = 0f
            for (i in filter.indices) sum += filter[i] * input[position + i]
            bytes.putShort((sum * 32767).roundToInt().coerceIn(-32768, 32767).toShort())
            phase += step
            position += phase / phases
            phase %= phases
        }
        out.write(bytes.array(), 0, bytes.position())
        val used = min(position, input.size)
        held = input.copyOfRange(used, input.size)
        position -= used
    }

    fun finish() = add(FloatArray(reach))

    private companion object {
        const val TARGET = 16_000
        const val LOBES = 12.0

        tailrec fun gcd(a: Int, b: Int): Int = if (b == 0) a else gcd(b, a % b)
    }
}
