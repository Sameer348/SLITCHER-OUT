package com.yourcompany.slither_out

import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the game and an offline audio bridge on the "slither_out/audio"
 * channel (the Android twin of ios/Runner/AudioBridge.swift). Sounds are
 * Flutter assets bundled in the APK; nothing is streamed or downloaded.
 */
class MainActivity : FlutterActivity() {
    private val effects = listOf("tap", "slither", "bump", "undo", "hint", "success", "star", "vision")
    private var pool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()
    private var music: MediaPlayer? = null
    private var musicRequested = false
    private var resumed = false

    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_GAME)
        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
        .build()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        loadEffects()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "slither_out/audio")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> {
                        (call.arguments as? String)?.let { play(it) }
                        result.success(null)
                    }
                    "musicStart" -> {
                        musicRequested = true
                        syncMusic()
                        result.success(null)
                    }
                    "musicStop" -> {
                        musicRequested = false
                        syncMusic()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun openAsset(file: String): AssetFileDescriptor? = try {
        val key = FlutterInjector.instance().flutterLoader()
            .getLookupKeyForAsset("assets/audio/$file")
        assets.openFd(key)
    } catch (e: Exception) {
        null
    }

    private fun loadEffects() {
        val p = SoundPool.Builder().setMaxStreams(6).setAudioAttributes(attributes).build()
        pool = p
        for (name in effects) {
            openAsset("$name.wav")?.use { fd -> soundIds[name] = p.load(fd, 1) }
        }
    }

    private fun play(name: String) {
        val id = soundIds[name] ?: return
        pool?.play(id, 1f, 1f, 1, 0, 1f)
    }

    private fun syncMusic() {
        if (musicRequested && resumed) {
            val player = music ?: createMusic() ?: return
            if (!player.isPlaying) player.start()
        } else {
            music?.takeIf { it.isPlaying }?.pause()
        }
    }

    private fun createMusic(): MediaPlayer? {
        val fd = openAsset("music_loop.m4a") ?: return null
        return try {
            MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_GAME)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                setDataSource(fd.fileDescriptor, fd.startOffset, fd.length)
                isLooping = true
                setVolume(0.3f, 0.3f)
                prepare()
            }.also { music = it }
        } catch (e: Exception) {
            null
        } finally {
            fd.close()
        }
    }

    override fun onResume() {
        super.onResume()
        resumed = true
        syncMusic()
    }

    override fun onPause() {
        resumed = false
        syncMusic()
        super.onPause()
    }

    override fun onDestroy() {
        music?.release()
        music = null
        pool?.release()
        pool = null
        super.onDestroy()
    }
}
