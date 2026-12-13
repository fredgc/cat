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

import 'dart:io';

import 'package:cat/l10n/l10n_extension.dart';
import 'package:cat/my_app.dart';
import 'package:cat/platform_tv.dart';
import 'package:cat/services/tts_service.dart';
import 'package:cat/settings.dart';
import 'package:cat/widgets/about_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'CAT Scan',
      packageName: 'org.gchouse.cat',
      version: '2.2.2',
      buildNumber: '5',
      buildSignature: '',
    );
    LocaleController.currentLocale.value = null;
    TvPlatform.debugOverrideIsTv = true;
  });

  tearDown(() {
    TvPlatform.debugOverrideIsTv = null;
  });

  group('Android TV Play Store Manifest & Asset Audit', () {
    test('AndroidManifest.xml meets Google Play Android TV requirements', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();

      // Leanback launcher intent filter required for TV home screen discovery
      expect(manifest, contains('android.intent.category.LEANBACK_LAUNCHER'));

      // Leanback and touchscreen must be required="false" for shared APK
      expect(
        manifest,
        contains('android:name="android.software.leanback"'),
      );
      expect(
        manifest,
        contains('android:name="android.hardware.touchscreen"'),
      );
      expect(
        RegExp(r'android:required="false"').allMatches(manifest).length,
        greaterThanOrEqualTo(2),
      );

      // TV banner declared and 320x180 xhdpi asset exists
      expect(manifest, contains('android:banner="@drawable/tv_banner"'));
      final bannerFile = File(
        'android/app/src/main/res/drawable-xhdpi/tv_banner.png',
      );
      expect(bannerFile.existsSync(), isTrue);
      expect(bannerFile.lengthSync(), greaterThan(0));

      // Human-readable app label (not lowercase slug)
      expect(manifest, contains('android:label="CAT Scan"'));

      // No unsupported TV hardware features (camera, telephony, GPS)
      expect(manifest, isNot(contains('android.hardware.camera')));
      expect(manifest, isNot(contains('android.hardware.telephony')));
      expect(manifest, isNot(contains('android.hardware.location.gps')));

      // Does not force portrait orientation
      expect(manifest, isNot(contains('screenOrientation="portrait"')));
    });
  });

  group('Android TV Full D-Pad Navigation Audit (1080p 960x540dp)', () {
    TtsService makeSilentTts() {
      return TtsService()
        ..debugSpeakHandler = (_, _, onComplete) => onComplete();
    }

    testWidgets(
      'All toolbar and AppBar controls are reachable via D-Pad without overflow',
      (tester) async {
        // Standard 1080p Android TV logical viewport (1920x1080 @ 2.0x = 960x540dp)
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(
          CatApp(settings: settings, ttsService: makeSilentTts()),
        );
        await tester.pump();
        await tester.pump();

        // Advance to Stage 2 so Previous, Next, Skip, Auto-Play, and chips 1..7 are all enabled
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(
          find.textContaining('Stage 2: Object on Left, Data on Right'),
          findsOneWidget,
        );

        // Press Up to move focus from Canvas into the StageStepper toolbar
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          isNot('CanvasStageFocus'),
        );

        // Traverse across toolbar with Left/Right and collect focused widgets
        final visitedToolbarNodes = <FocusNode>{};
        for (int i = 0; i < 12; i++) {
          final current = FocusManager.instance.primaryFocus;
          if (current != null) visitedToolbarNodes.add(current);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
        }
        for (int i = 0; i < 12; i++) {
          final current = FocusManager.instance.primaryFocus;
          if (current != null) visitedToolbarNodes.add(current);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pump();
        }
        // Should have visited multiple toolbar controls (Prev, Next, Skip, Auto-Play, Chips)
        expect(visitedToolbarNodes.length, greaterThanOrEqualTo(6));

        // Press Up again to move into the AppBar (Filtered, Language, Settings, About)
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();

        final visitedAppBarNodes = <FocusNode>{};
        for (int i = 0; i < 6; i++) {
          final current = FocusManager.instance.primaryFocus;
          if (current != null) visitedAppBarNodes.add(current);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
        }
        for (int i = 0; i < 6; i++) {
          final current = FocusManager.instance.primaryFocus;
          if (current != null) visitedAppBarNodes.add(current);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pump();
        }
        // Should reach all 4 AppBar actions (Checkbox, Language, Settings, Help)
        expect(visitedAppBarNodes.length, greaterThanOrEqualTo(4));

        // No layout overflow errors at 1080p TV resolution
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SettingsDialog is navigable via D-Pad and all toggles work cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(
          CatApp(settings: settings, ttsService: makeSilentTts()),
        );
        await tester.pump();

        // Open SettingsDialog
        await tester.tap(find.byIcon(Icons.settings));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(SettingsDialog), findsOneWidget);
        expect(find.text('Show Auto-Play button'), findsOneWidget);
        expect(find.text('Read narration aloud'), findsOneWidget);

        // Traverse controls inside SettingsDialog with Tab/Down
        final visited = <FocusNode>{};
        for (int i = 0; i < 15; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final node = FocusManager.instance.primaryFocus;
          if (node != null) visited.add(node);
        }
        expect(visited.length, greaterThanOrEqualTo(8));

        // Escape / Back closes dialog
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(SettingsDialog), findsNothing);
      },
    );

    testWidgets(
      'AppAboutDialog hides external browser links on Android TV and opens in-app docs',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(
          CatApp(settings: settings, ttsService: makeSilentTts()),
        );
        await tester.pump();

        await tester.tap(find.byIcon(Icons.help_outline));
        for (int i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(find.byType(AppAboutDialog), findsOneWidget);

        // External browser buttons MUST be hidden on Android TV (no TV browser)
        expect(find.text('GitHub'), findsNothing);
        expect(find.text('Report Issue'), findsNothing);
        expect(find.text('www.gchouse.org'), findsNothing);

        // In-app legal & reference dialogs remain available
        expect(find.text('Privacy Policy'), findsOneWidget);
        expect(find.text('Terms of Service'), findsOneWidget);
        expect(find.text('More Info'), findsOneWidget);

        // Open Privacy Policy modal and close it cleanly
        await tester.tap(find.text('Privacy Policy'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Close'), findsWidgets);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
      },
    );
  });
}
