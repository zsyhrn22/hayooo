package id.hayooo.app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.media.AudioManager
import android.net.Uri
import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var audioPlayer: HayoooAudioPlayer? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        volumeControlStream = AudioManager.STREAM_MUSIC
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        audioPlayer?.release()
        val player = HayoooAudioPlayer(applicationContext)
        audioPlayer = player

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isEnabled" -> result.success(player.getEnabled())
                "setEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    player.setEnabled(enabled)
                    result.success(null)
                }
                "setMusic" -> {
                    val track = call.argument<String>("track") ?: "none"
                    val volume = (call.argument<Double>("volume") ?: 0.35).toFloat()
                    player.setMusic(track, volume)
                    result.success(null)
                }
                "playSfx" -> {
                    val name = call.argument<String>("name") ?: ""
                    val volume = (call.argument<Double>("volume") ?: 1.0).toFloat()
                    player.playSfx(name, volume)
                    result.success(null)
                }
                "setPaused" -> {
                    val paused = call.argument<Boolean>("paused") ?: false
                    player.setPaused(paused)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PRIVACY_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "setProtected" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    runOnUiThread {
                        if (enabled) {
                            window.setFlags(
                                WindowManager.LayoutParams.FLAG_SECURE,
                                WindowManager.LayoutParams.FLAG_SECURE,
                            )
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BILLING_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openManageSubscriptions" -> {
                    val rawUri = call.arguments as? String
                    val parsed = rawUri?.let { Uri.parse(it) }
                    val allowed =
                        parsed != null &&
                            parsed.scheme == "https" &&
                            parsed.host == "play.google.com" &&
                            parsed.path == "/store/account/subscriptions"
                    if (!allowed) {
                        result.error("invalid_uri", "Disallowed subscription URI", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(Intent.ACTION_VIEW, parsed).apply {
                            addCategory(Intent.CATEGORY_BROWSABLE)
                        }
                        startActivity(intent)
                        result.success(null)
                    } catch (_: ActivityNotFoundException) {
                        result.error("activity_not_found", "No browser or Play Store", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onPause() {
        audioPlayer?.setPaused(true)
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        audioPlayer?.setPaused(false)
    }

    override fun onDestroy() {
        audioPlayer?.release()
        audioPlayer = null
        super.onDestroy()
    }

    companion object {
        private const val PRIVACY_CHANNEL = "id.hayooo.app/privacy"
        private const val BILLING_CHANNEL = "id.hayooo.app/billing"
        private const val AUDIO_CHANNEL = "id.hayooo.app/audio"
    }
}
