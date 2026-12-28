package id.hayooo.app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.SoundPool
import android.os.Build
import android.os.Handler
import android.os.Looper
import kotlin.math.abs

/**
 * Offline native audio player for Hayooo.
 * Uses [MediaPlayer] for seamless looping ambient beds and [SoundPool] for
 * low-latency sound effects, with mute persistence and audio focus handling.
 */
class HayoooAudioPlayer(private val context: Context) {
    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    private val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val handler = Handler(Looper.getMainLooper())
    private val soundIds = mutableMapOf<String, Int>()
    private val loadedSounds = mutableSetOf<Int>()

    private val musicAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_GAME)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()

    private val soundPool: SoundPool = SoundPool.Builder()
        .setMaxStreams(6)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()

    private var musicPlayer: MediaPlayer? = null
    private var activeTrack: String = "none"
    private var desiredTrack: String = "none"
    private var desiredVolume: Float = 0.4f
    private var currentVolume: Float = 0.0f
    private var isPaused: Boolean = false
    private var hasAudioFocus: Boolean = false
    private var isDucked: Boolean = false
    private var isEnabled: Boolean = prefs.getBoolean(KEY_SOUND_ENABLED, true)
    private var rampRunnable: Runnable? = null
    private var focusRequest: AudioFocusRequest? = null

    private val focusChangeListener = AudioManager.OnAudioFocusChangeListener { change ->
        handler.post {
            when (change) {
                AudioManager.AUDIOFOCUS_LOSS -> {
                    hasAudioFocus = false
                    isDucked = false
                    pauseMusicOnly()
                }
                AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                    hasAudioFocus = false
                    isDucked = false
                    pauseMusicOnly()
                }
                AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                    isDucked = true
                    if (isEnabled && !isPaused) {
                        rampVolumeTo(desiredVolume * DUCK_FACTOR)
                    }
                }
                AudioManager.AUDIOFOCUS_GAIN -> {
                    hasAudioFocus = true
                    isDucked = false
                    syncMusic()
                }
            }
        }
    }

    init {
        soundPool.setOnLoadCompleteListener { _, sampleId, status ->
            if (status == 0) {
                loadedSounds.add(sampleId)
            }
        }
        loadSfx("card_peek", R.raw.sfx_card_peek)
        loadSfx("card_pass", R.raw.sfx_card_pass)
        loadSfx("timer_tick", R.raw.sfx_timer_tick)
        loadSfx("timer_end", R.raw.sfx_timer_end)
        loadSfx("eliminate", R.raw.sfx_eliminate)
        loadSfx("reveal_good", R.raw.sfx_reveal_good)
        loadSfx("reveal_dark", R.raw.sfx_reveal_dark)
        loadSfx("win_good", R.raw.sfx_win_good)
        loadSfx("win_dark", R.raw.sfx_win_dark)
        loadSfx("win_jester", R.raw.sfx_win_jester)
    }

    private fun loadSfx(key: String, resId: Int) {
        try {
            soundIds[key] = soundPool.load(context, resId, 1)
        } catch (_: RuntimeException) {
            // Gracefully ignore missing audio hardware or decoder errors.
        }
    }

    fun getEnabled(): Boolean = isEnabled

    fun setEnabled(enabled: Boolean) {
        isEnabled = enabled
        prefs.edit().putBoolean(KEY_SOUND_ENABLED, enabled).apply()
        if (!enabled) {
            stopMusicImmediate()
        } else {
            syncMusic()
        }
    }

    fun setMusic(track: String, volume: Float) {
        desiredTrack = track
        desiredVolume = volume.coerceIn(0f, 1f)
        syncMusic()
    }

    fun setPaused(paused: Boolean) {
        isPaused = paused
        if (paused) {
            pauseMusicOnly()
            abandonAudioFocus()
        } else {
            syncMusic()
        }
    }

    private fun pauseMusicOnly() {
        cancelRamp()
        try {
            if (musicPlayer?.isPlaying == true) {
                musicPlayer?.pause()
            }
        } catch (_: IllegalStateException) {
        }
    }

    private fun requestAudioFocus(): Boolean {
        if (hasAudioFocus) return true
        val result = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val req = focusRequest ?: AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(musicAttributes)
                .setAcceptsDelayedFocusGain(false)
                .setOnAudioFocusChangeListener(focusChangeListener)
                .build()
                .also { focusRequest = it }
            audioManager.requestAudioFocus(req)
        } else {
            @Suppress("DEPRECATION")
            audioManager.requestAudioFocus(
                focusChangeListener,
                AudioManager.STREAM_MUSIC,
                AudioManager.AUDIOFOCUS_GAIN,
            )
        }
        hasAudioFocus = result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        return hasAudioFocus
    }

    private fun abandonAudioFocus() {
        hasAudioFocus = false
        isDucked = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focusRequest?.let { audioManager.abandonAudioFocusRequest(it) }
        } else {
            @Suppress("DEPRECATION")
            audioManager.abandonAudioFocus(focusChangeListener)
        }
    }

    fun playSfx(name: String, volume: Float) {
        if (!isEnabled || isPaused) return
        val soundId = soundIds[name] ?: return
        if (!loadedSounds.contains(soundId)) return
        val v = volume.coerceIn(0f, 1f)
        try {
            soundPool.play(soundId, v, v, 1, 0, 1.0f)
        } catch (_: RuntimeException) {
        }
    }

    private fun syncMusic() {
        cancelRamp()
        if (!isEnabled) {
            stopMusicImmediate()
            return
        }
        if (isPaused) {
            return
        }
        if (desiredTrack == "none" || desiredVolume <= 0.001f) {
            if (musicPlayer != null) {
                rampVolumeTo(0f) {
                    stopMusicImmediate()
                }
            } else {
                abandonAudioFocus()
            }
            return
        }

        val targetVolume = if (isDucked) desiredVolume * DUCK_FACTOR else desiredVolume
        val resId = when (desiredTrack) {
            "lounge" -> R.raw.bgm_lounge
            "tension" -> R.raw.bgm_tension
            else -> null
        } ?: run {
            stopMusicImmediate()
            return
        }

        if (!requestAudioFocus()) {
            pauseMusicOnly()
            return
        }

        if (activeTrack == desiredTrack && musicPlayer != null) {
            try {
                if (musicPlayer?.isPlaying == false) {
                    musicPlayer?.start()
                }
                rampVolumeTo(targetVolume)
            } catch (_: IllegalStateException) {
                startTrack(desiredTrack, resId, targetVolume)
            }
            return
        }

        if (musicPlayer != null) {
            rampVolumeTo(0f) {
                startTrack(desiredTrack, resId, targetVolume)
            }
        } else {
            startTrack(desiredTrack, resId, targetVolume)
        }
    }

    private fun startTrack(track: String, resId: Int, targetVolume: Float) {
        stopMusicImmediate()
        if (!isEnabled || isPaused || !requestAudioFocus()) return
        try {
            val mp = MediaPlayer.create(context, resId) ?: return
            mp.isLooping = true
            mp.setAudioAttributes(musicAttributes)
            currentVolume = 0f
            mp.setVolume(0f, 0f)
            mp.start()
            musicPlayer = mp
            activeTrack = track
            rampVolumeTo(targetVolume)
        } catch (_: RuntimeException) {
            stopMusicImmediate()
        } catch (_: IllegalStateException) {
            stopMusicImmediate()
        }
    }

    private fun rampVolumeTo(target: Float, onComplete: (() -> Unit)? = null) {
        cancelRamp()
        val mp = musicPlayer ?: run {
            onComplete?.invoke()
            return
        }
        val steps = 8
        val stepDelayMs = 28L
        val start = currentVolume
        val delta = target - start
        if (abs(delta) < 0.01f) {
            currentVolume = target
            try {
                mp.setVolume(target, target)
            } catch (_: IllegalStateException) {
            }
            onComplete?.invoke()
            return
        }
        var step = 0
        val runnable = object : Runnable {
            override fun run() {
                step += 1
                val fraction = (step.toFloat() / steps).coerceIn(0f, 1f)
                val next = start + delta * fraction
                currentVolume = next
                try {
                    musicPlayer?.setVolume(next, next)
                } catch (_: IllegalStateException) {
                }
                if (step < steps) {
                    handler.postDelayed(this, stepDelayMs)
                } else {
                    rampRunnable = null
                    onComplete?.invoke()
                }
            }
        }
        rampRunnable = runnable
        handler.post(runnable)
    }

    private fun cancelRamp() {
        rampRunnable?.let { handler.removeCallbacks(it) }
        rampRunnable = null
    }

    private fun stopMusicImmediate() {
        cancelRamp()
        activeTrack = "none"
        currentVolume = 0f
        try {
            musicPlayer?.stop()
        } catch (_: IllegalStateException) {
        }
        try {
            musicPlayer?.release()
        } catch (_: RuntimeException) {
        }
        musicPlayer = null
        abandonAudioFocus()
    }

    fun release() {
        stopMusicImmediate()
        soundPool.release()
    }

    companion object {
        private const val PREFS_NAME = "hayooo_prefs"
        private const val KEY_SOUND_ENABLED = "sound_enabled"
        private const val DUCK_FACTOR = 0.25f
    }
}
