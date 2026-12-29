package krd.deng.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.view.WindowManager
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private var audio: MethodChannel? = null
    private var shared: Uri? = null
    private var picking: MethodChannel.Result? = null
    private var pickingPhoto: MethodChannel.Result? = null
    private var saving: Pair<File, MethodChannel.Result>? = null
    private val decoder = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        // The first frame shows the same red dot in the same place, so the launch
        // screen goes at once: fading it out would make the dot blink.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
        super.onCreate(savedInstanceState)
        // Coming back from the recents list repeats the old intent: not a new share.
        val repeated = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !repeated) shared = audioIn(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        shared = audioIn(intent) ?: return
        audio?.invokeMethod("shared", null)
    }

    private fun audioIn(intent: Intent): Uri? = when (intent.action) {
        Intent.ACTION_VIEW -> intent.data
        Intent.ACTION_SEND ->
            if (Build.VERSION.SDK_INT >= 33) {
                intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra(Intent.EXTRA_STREAM)
            }
        else -> null
    }?.takeIf { it.scheme == "content" }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "deng/screen").setMethodCallHandler { call, result ->
            if (call.method != "keepOn") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            if (call.arguments == true) window.addFlags(flag) else window.clearFlags(flag)
            result.success(null)
        }
        audio = MethodChannel(messenger, "deng/audio").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasShared" -> result.success(shared != null)
                    "takeShared" -> {
                        result.success(shared?.toString())
                        shared = null
                    }
                    "pick" -> pick(result)
                    "decode" -> decode(call, result)
                    else -> result.notImplemented()
                }
            }
        }
        MethodChannel(messenger, "deng/photo").setMethodCallHandler { call, result ->
            when (call.method) {
                "pick" -> pickPhoto(result)
                "save" -> savePicture(File(call.argument<String>("path")!!), result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, "deng/assistant").setMethodCallHandler { call, result ->
            if (call.method == "ask") ask(call, result) else result.notImplemented()
        }
    }

    /**
     * Hands a text to another app: shared to it, or if it takes no text, by opening it.
     * Without the app its page opens in the browser. The text is on the clipboard too.
     */
    private fun ask(call: MethodCall, result: MethodChannel.Result) {
        val app = call.argument<String>("package")!!
        val ways = listOfNotNull(
            Intent(Intent.ACTION_SEND)
                .setType("text/plain")
                .putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                .setPackage(app),
            packageManager.getLaunchIntentForPackage(app),
            Intent(Intent.ACTION_VIEW, Uri.parse(call.argument<String>("page"))),
        )
        for (way in ways) {
            try {
                startActivity(way.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            } catch (e: ActivityNotFoundException) {
                continue
            } catch (e: SecurityException) {
                continue
            }
            Toast.makeText(applicationContext, call.argument<String>("hint"), Toast.LENGTH_LONG).show()
            result.success(null)
            return
        }
        result.error("ask", "Nothing can open $app", null)
    }

    private fun pick(result: MethodChannel.Result) {
        picking?.success(null)
        picking = result
        val intent = Intent(Intent.ACTION_GET_CONTENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("audio/*", "application/ogg"))
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, PICK)
        } catch (e: ActivityNotFoundException) {
            picking = null
            result.error("pick", e.message, null)
        }
    }

    /** Opens the phone's own photo picker, which needs no permission. */
    private fun pickPhoto(result: MethodChannel.Result) {
        pickingPhoto?.success(null)
        pickingPhoto = result
        val content = Intent(Intent.ACTION_GET_CONTENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/*")
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                try {
                    val images = Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
                    @Suppress("DEPRECATION")
                    startActivityForResult(images, PICK_PHOTO)
                    return
                } catch (e: ActivityNotFoundException) {
                    // A phone without the picker still has its files.
                }
            }
            @Suppress("DEPRECATION")
            startActivityForResult(content, PICK_PHOTO)
        } catch (e: ActivityNotFoundException) {
            pickingPhoto = null
            result.error("pick", e.message, null)
        }
    }

    /**
     * Puts a picture in the gallery. Before Android 10 that needs access to every file
     * on the phone, so there the person chooses the place instead. Answers whether it
     * was saved.
     */
    private fun savePicture(picture: File, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, picture.name)
                put(MediaStore.MediaColumns.MIME_TYPE, "image/png")
                put(MediaStore.MediaColumns.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Deng")
            }
            write(picture, result) {
                contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)!!
            }
            return
        }
        saving?.second?.success(false)
        saving = picture to result
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/png")
            .putExtra(Intent.EXTRA_TITLE, picture.name)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, SAVE)
        } catch (e: ActivityNotFoundException) {
            saving = null
            result.error("save", e.message, null)
        }
    }

    private fun write(picture: File, result: MethodChannel.Result, place: () -> Uri) {
        val main = Handler(Looper.getMainLooper())
        decoder.execute {
            var target: Uri? = null
            try {
                target = place()
                contentResolver.openOutputStream(target)!!.use { out ->
                    picture.inputStream().use { it.copyTo(out) }
                }
                main.post { result.success(true) }
            } catch (e: Exception) {
                // Half a picture is not left behind in the gallery.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    target?.let { contentResolver.delete(it, null, null) }
                }
                main.post { result.error("save", e.toString(), null) }
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == PICK) {
            picking?.success(data?.data?.toString().takeIf { resultCode == Activity.RESULT_OK })
            picking = null
            return
        }
        if (requestCode == PICK_PHOTO) {
            val result = pickingPhoto ?: return
            pickingPhoto = null
            val source = data?.data?.takeIf { resultCode == Activity.RESULT_OK }
            if (source == null) result.success(null) else readPhoto(source, result)
            return
        }
        if (requestCode == SAVE) {
            val (picture, result) = saving ?: return
            saving = null
            val target = data?.data?.takeIf { resultCode == Activity.RESULT_OK }
            if (target == null) result.success(false) else write(picture, result) { target }
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun decode(call: MethodCall, result: MethodChannel.Result) {
        val source = Uri.parse(call.argument<String>("source")!!)
        val target = File(call.argument<String>("path")!!)
        val main = Handler(Looper.getMainLooper())
        decoder.execute {
            try {
                AudioDecoder(applicationContext).decode(source, target)
                main.post { result.success(null) }
            } catch (e: Exception) {
                target.delete()
                main.post { result.error("decode", e.toString(), null) }
            }
        }
    }

    private fun readPhoto(source: Uri, result: MethodChannel.Result) {
        val main = Handler(Looper.getMainLooper())
        decoder.execute {
            val target = File(cacheDir, "photo_${System.nanoTime()}.jpg")
            try {
                PhotoReader(applicationContext).read(source, target)
                main.post { result.success(target.path) }
            } catch (e: Exception) {
                target.delete()
                main.post { result.error("photo", e.toString(), null) }
            } catch (e: OutOfMemoryError) {
                target.delete()
                main.post { result.error("photo", e.toString(), null) }
            }
        }
    }

    override fun onDestroy() {
        decoder.shutdown()
        super.onDestroy()
    }

    private companion object {
        const val PICK = 4201
        const val PICK_PHOTO = 4202
        const val SAVE = 4203
    }
}
