// Copyright 2026 Fred Gylys-Colwell.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridges Dart to native Android Text-to-Speech (`org.gchouse.cat/tts`) and
/// normalizes mathematical notation into spoken phrasing.
class TtsService {
  static const MethodChannel _channel = MethodChannel('org.gchouse.cat/tts');

  int _utteranceCounter = 0;
  String? _activeUtteranceId;
  VoidCallback? _activeOnComplete;
  Timer? _safetyTimer;
  bool _handlerRegistered = false;

  /// Optional test hook to intercept spoken utterances without invoking the
  /// platform channel.
  @visibleForTesting
  void Function(String normalizedText, String locale, VoidCallback onComplete)?
  debugSpeakHandler;

  TtsService() {
    _ensureHandler();
  }

  void _ensureHandler() {
    if (_handlerRegistered) return;
    _handlerRegistered = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onComplete') {
        final String? completedId = call.arguments as String?;
        if (completedId != null && completedId == _activeUtteranceId) {
          _completeActiveUtterance();
        }
      }
    });
  }

  void _completeActiveUtterance() {
    _safetyTimer?.cancel();
    _safetyTimer = null;
    final cb = _activeOnComplete;
    _activeUtteranceId = null;
    _activeOnComplete = null;
    cb?.call();
  }

  /// Normalizes mathematical formulas and symbols into clear spoken text.
  ///
  /// For English (`en`), expands formulas such as `x·cos(θ) + y·sin(θ) = r`,
  /// `∫₀²π`, `w_b(l) = b² / (π⁴(1 - 4l²))`, and `1/|r|` into natural spoken
  /// phrases. For other locales, replaces raw Unicode math symbols with clean
  /// pronounceable equivalents while preserving localized wording.
  static String normalizeForSpeech(String text, {String languageCode = 'en'}) {
    String out = text;

    if (languageCode == 'en') {
      // Specific formulas from the CAT Scan narrative
      out = out.replaceAll(
        'x·cos(θ) + y·sin(θ) = r',
        'x cosine theta plus y sine theta equals r',
      );
      out = out.replaceAll(
        'r(θ) = x·cos(θ) + y·sin(θ)',
        'r of theta equals x cosine theta plus y sine theta',
      );
      out = out.replaceAll(
        'g(x·cos θ + y·sin θ, θ)',
        'g of x cosine theta plus y sine theta, comma theta',
      );
      out = out.replaceAll(
        'w_b(l) = b² / (π⁴(1 - 4l²))',
        'w sub b of l equals b squared divided by pi to the fourth times 1 minus 4 l squared',
      );
      out = out.replaceAll('g(L) = ∫_L f ds', 'g of L equals the integral along L of f d s');
      out = out.replaceAll('∫₀²π', 'the integral from 0 to 2 pi of ');
      out = out.replaceAll('∫_L', 'the integral along L of ');
      out = out.replaceAll('1/|r|', '1 over the absolute value of r');
      out = out.replaceAll('|r|', 'the absolute value of r');
      out = out.replaceAll('f(x, y)', 'f of x, y');
      out = out.replaceAll('g(r, θ)', 'g of r, theta');
      out = out.replaceAll('g(L)', 'g of L');
      out = out.replaceAll('dθ', 'd theta');
      out = out.replaceAll('(-1 to 1)', 'negative 1 to 1');
      out = out.replaceAll('(0 to 2π)', '0 to 2 pi');
      out = out.replaceAll('0 to 2π', '0 to 2 pi');
      out = out.replaceAll('2π', '2 pi');
      out = out.replaceAll('≈', 'approximately ');
      out = out.replaceAll('θ', 'theta');
      out = out.replaceAll('π', 'pi');
      out = out.replaceAll('∫', 'integral ');
      out = out.replaceAll('²', ' squared');
      out = out.replaceAll('⁴', ' to the fourth');
      out = out.replaceAll('·', ' ');
      out = out.replaceAll('—', ', ');
    } else {
      // Cross-locale safe cleanup for raw Unicode math symbols
      out = out.replaceAll('∫₀²π', '∫ 0..2π ');
      out = out.replaceAll('·', ' ');
      out = out.replaceAll('—', ', ');
      out = out.replaceAll('≈', ' ~ ');
    }

    // Collapse repeated whitespace
    out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    return out;
  }

  /// Speaks [text] using device TTS in [languageCode], calling [onComplete]
  /// when finished (or immediately on platforms without native TTS).
  Future<void> speak(
    String text, {
    required String languageCode,
    VoidCallback? onComplete,
  }) async {
    _safetyTimer?.cancel();
    _safetyTimer = null;

    final String normalized = normalizeForSpeech(
      text,
      languageCode: languageCode,
    );
    if (normalized.isEmpty) {
      onComplete?.call();
      return;
    }

    final String utteranceId = 'cat_tts_${++_utteranceCounter}';
    _activeUtteranceId = utteranceId;
    _activeOnComplete = onComplete;

    if (debugSpeakHandler != null) {
      debugSpeakHandler!(normalized, languageCode, () {
        if (_activeUtteranceId == utteranceId) {
          _completeActiveUtterance();
        }
      });
      return;
    }

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _completeActiveUtterance();
      return;
    }

    // Safety timeout in case the TTS engine drops an utterance callback.
    final int estimatedSeconds = (normalized.length / 10).ceil().clamp(8, 45);
    _safetyTimer = Timer(Duration(seconds: estimatedSeconds), () {
      if (_activeUtteranceId == utteranceId) {
        _completeActiveUtterance();
      }
    });

    try {
      await _channel.invokeMethod<bool>('speak', {
        'text': normalized,
        'locale': languageCode,
        'utteranceId': utteranceId,
      });
    } catch (_) {
      if (_activeUtteranceId == utteranceId) {
        _completeActiveUtterance();
      }
    }
  }

  /// Immediately stops any in-progress speech.
  Future<void> stop() async {
    _safetyTimer?.cancel();
    _safetyTimer = null;
    _activeUtteranceId = null;
    _activeOnComplete = null;

    if (debugSpeakHandler != null) {
      return;
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      await _channel.invokeMethod<bool>('stop');
    } catch (_) {}
  }

  /// Releases resources and stops any active utterance.
  void dispose() {
    _safetyTimer?.cancel();
    _safetyTimer = null;
    _activeUtteranceId = null;
    _activeOnComplete = null;
    unawaited(stop());
  }
}
