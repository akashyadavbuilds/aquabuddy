package com.codingja.aquabuddy

import android.media.MediaPlayer
import android.media.Ringtone
import android.media.RingtoneManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    private val channelName = "com.codingja.aquabuddy/audio"
    private var mediaPlayer: MediaPlayer? = null
    private var activeRingtone: Ringtone? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getLocalTimezone" -> {
                        result.success(TimeZone.getDefault().id)
                    }
                    "playRawSound" -> {
                        val name = call.argument<String>("name")
                        stopActiveAudio()
                        if (name == null) {
                            playDefaultNotificationRingtone()
                            result.success(true)
                        } else {
                            val resId = resources.getIdentifier(name, "raw", packageName)
                            if (resId != 0) {
                                val player = MediaPlayer.create(this, resId)
                                if (player != null) {
                                    mediaPlayer = player
                                    player.setOnCompletionListener {
                                        it.release()
                                        if (mediaPlayer === it) {
                                            mediaPlayer = null
                                        }
                                    }
                                    player.start()
                                    result.success(true)
                                } else {
                                    result.success(false)
                                }
                            } else {
                                result.success(false)
                            }
                        }
                    }
                    "stopSound" -> {
                        stopActiveAudio()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun playDefaultNotificationRingtone() {
        try {
            val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val ringtone = RingtoneManager.getRingtone(applicationContext, uri)
            activeRingtone = ringtone
            ringtone?.play()
        } catch (_: Exception) {
            // Ignore ringtone preview failures on restricted devices
        }
    }

    private fun stopActiveAudio() {
        try {
            mediaPlayer?.let {
                if (it.isPlaying) it.stop()
                it.release()
            }
        } catch (_: Exception) {
        } finally {
            mediaPlayer = null
        }
        try {
            activeRingtone?.stop()
        } catch (_: Exception) {
        } finally {
            activeRingtone = null
        }
    }

    override fun onDestroy() {
        stopActiveAudio()
        super.onDestroy()
    }
}
