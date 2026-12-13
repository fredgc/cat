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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Detects whether the app is running on Android TV (Leanback / TV UI mode).
class TvPlatform {
  static const MethodChannel _channel = MethodChannel(
    'org.gchouse.cat/platform',
  );

  static bool _isAndroidTv = false;

  /// Optional test override for simulating Android TV in unit/widget tests.
  @visibleForTesting
  static bool? debugOverrideIsTv;

  /// Whether the current device is Android TV.
  static bool get isAndroidTv => debugOverrideIsTv ?? _isAndroidTv;

  /// Queries the Android platform for TV / Leanback capabilities.
  ///
  /// Safe to call on all platforms; returns `false` on web, desktop, or if the
  /// native channel is unavailable.
  static Future<bool> detect() async {
    if (debugOverrideIsTv != null) {
      return debugOverrideIsTv!;
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _isAndroidTv = false;
      return false;
    }
    try {
      final bool? result = await _channel.invokeMethod<bool>('isAndroidTv');
      _isAndroidTv = result ?? false;
    } catch (_) {
      _isAndroidTv = false;
    }
    return _isAndroidTv;
  }
}
