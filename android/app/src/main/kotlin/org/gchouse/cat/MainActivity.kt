package org.gchouse.cat

import android.app.UiModeManager
import android.content.Context
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    companion object {
        private const val PLATFORM_CHANNEL = "org.gchouse.cat/platform"
        private const val TTS_CHANNEL = "org.gchouse.cat/tts"
    }

    private var tts: TextToSpeech? = null
    private var ttsReady: Boolean = false
    private var ttsChannel: MethodChannel? = null
    private var pendingText: String? = null
    private var pendingLocale: String? = null
    private var pendingUtteranceId: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PLATFORM_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isAndroidTv" -> {
                        val uiModeManager =
                            getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager
                        val isTvUiMode =
                            uiModeManager?.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION
                        val hasLeanback =
                            packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK)
                        result.success(isTvUiMode || hasLeanback)
                    }
                    else -> result.notImplemented()
                }
            }

        ttsChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TTS_CHANNEL)
        ttsChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "speak" -> {
                    val text = call.argument<String>("text") ?: ""
                    val localeTag = call.argument<String>("locale") ?: "en"
                    val utteranceId = call.argument<String>("utteranceId") ?: "cat_tts"
                    speakText(text, localeTag, utteranceId)
                    result.success(true)
                }
                "stop" -> {
                    pendingText = null
                    pendingLocale = null
                    pendingUtteranceId = null
                    tts?.stop()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun ensureTtsInitialized() {
        if (tts == null) {
            tts = TextToSpeech(this, this)
        }
    }

    private fun speakText(text: String, localeTag: String, utteranceId: String) {
        if (text.isBlank()) {
            notifyTtsComplete(utteranceId)
            return
        }
        ensureTtsInitialized()
        if (!ttsReady) {
            pendingText = text
            pendingLocale = localeTag
            pendingUtteranceId = utteranceId
            return
        }
        val engine = tts ?: run {
            notifyTtsComplete(utteranceId)
            return
        }
        val locale = Locale.forLanguageTag(localeTag)
        val langResult = engine.setLanguage(locale)
        if (langResult == TextToSpeech.LANG_MISSING_DATA ||
            langResult == TextToSpeech.LANG_NOT_SUPPORTED
        ) {
            engine.setLanguage(Locale.US)
        }
        val status = engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, utteranceId)
        if (status == TextToSpeech.ERROR) {
            notifyTtsComplete(utteranceId)
        }
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            ttsReady = true
            tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}

                override fun onDone(utteranceId: String?) {
                    if (utteranceId != null) {
                        notifyTtsComplete(utteranceId)
                    }
                }

                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) {
                    if (utteranceId != null) {
                        notifyTtsComplete(utteranceId)
                    }
                }

                override fun onError(utteranceId: String?, errorCode: Int) {
                    if (utteranceId != null) {
                        notifyTtsComplete(utteranceId)
                    }
                }
            })
            val text = pendingText
            val locale = pendingLocale
            val id = pendingUtteranceId
            pendingText = null
            pendingLocale = null
            pendingUtteranceId = null
            if (text != null && id != null) {
                speakText(text, locale ?: "en", id)
            }
        } else {
            ttsReady = false
            val id = pendingUtteranceId
            pendingText = null
            pendingLocale = null
            pendingUtteranceId = null
            if (id != null) {
                notifyTtsComplete(id)
            }
        }
    }

    private fun notifyTtsComplete(utteranceId: String) {
        runOnUiThread {
            ttsChannel?.invokeMethod("onComplete", utteranceId)
        }
    }

    override fun onDestroy() {
        tts?.stop()
        tts?.shutdown()
        tts = null
        ttsReady = false
        super.onDestroy()
    }
}
