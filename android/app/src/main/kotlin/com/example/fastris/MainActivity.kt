package com.example.fastris

import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val soundIds = HashMap<String, Int>()
    private var bgmPlayer: MediaPlayer? = null
    private var isMuted = false
    private var bgmRequested = false

    private val sfxAssets = listOf(
        "audio/step.wav",
        "audio/wall_bump.wav",
        "audio/snap_1.wav",
        "audio/snap_2.wav",
        "audio/snap_3.wav",
        "audio/snap_4.wav",
        "audio/snap_5.wav",
        "audio/line_lock.wav",
        "audio/extra_life.wav",
        "audio/life_lost.wav",
        "audio/game_over.wav",
        "audio/level_win.wav"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initSoundPool()

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "kikitris/audio"
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "playSfx" -> {
                        val asset = call.argument<String>("asset")
                        val volume = (call.argument<Double>("volume") ?: 0.75).toFloat()
                        if (!isMuted && asset != null) {
                            val id = soundIds[asset]
                            if (id != null && id != 0) {
                                soundPool?.play(id, volume, volume, 1, 0, 1.0f)
                            }
                        }
                        result.success(null)
                    }
                    "startBgm" -> {
                        bgmRequested = true
                        if (!isMuted) {
                            ensureBgmPlaying()
                        }
                        result.success(null)
                    }
                    "setMuted" -> {
                        isMuted = call.argument<Boolean>("muted") ?: false
                        if (isMuted) {
                            bgmPlayer?.let {
                                if (it.isPlaying) it.pause()
                            }
                        } else if (bgmRequested) {
                            ensureBgmPlaying()
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Throwable) {
                // Never allow an audio call to crash the game activity
                result.success(null)
            }
        }
    }

    private fun initSoundPool() {
        try {
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()

            val pool = SoundPool.Builder()
                .setMaxStreams(6)
                .setAudioAttributes(attrs)
                .build()
            soundPool = pool

            val loader = FlutterInjector.instance().flutterLoader()
            for (asset in sfxAssets) {
                try {
                    val key = loader.getLookupKeyForAsset("assets/$asset")
                    val afd: AssetFileDescriptor = assets.openFd(key)
                    val id = pool.load(afd, 1)
                    afd.close()
                    soundIds[asset] = id
                } catch (_: Throwable) {
                }
            }
        } catch (_: Throwable) {
        }
    }

    private fun ensureBgmPlaying() {
        try {
            if (bgmPlayer == null) {
                val loader = FlutterInjector.instance().flutterLoader()
                val key = loader.getLookupKeyForAsset("assets/audio/bgm_loop.wav")
                val afd = assets.openFd(key)
                val mp = MediaPlayer()
                mp.setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_GAME)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                mp.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                afd.close()
                mp.isLooping = true
                mp.setVolume(0.28f, 0.28f)
                mp.prepare()
                bgmPlayer = mp
            }
            bgmPlayer?.let {
                if (!it.isPlaying) it.start()
            }
        } catch (_: Throwable) {
        }
    }

    override fun onPause() {
        try {
            bgmPlayer?.let {
                if (it.isPlaying) it.pause()
            }
        } catch (_: Throwable) {
        }
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        try {
            if (bgmRequested && !isMuted) {
                bgmPlayer?.let {
                    if (!it.isPlaying) it.start()
                }
            }
        } catch (_: Throwable) {
        }
    }

    override fun onDestroy() {
        try {
            bgmPlayer?.release()
            bgmPlayer = null
            soundPool?.release()
            soundPool = null
        } catch (_: Throwable) {
        }
        super.onDestroy()
    }
}
