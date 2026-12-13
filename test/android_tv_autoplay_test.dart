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

import 'package:cat/l10n/l10n_extension.dart';
import 'package:cat/models/demo_choreographer.dart';
import 'package:cat/models/radon_engine.dart';
import 'package:cat/my_app.dart';
import 'package:cat/platform_tv.dart';
import 'package:cat/services/tts_service.dart';
import 'package:cat/settings.dart';
import 'package:cat/widgets/auto_crawl_scroll_view.dart';
import 'package:cat/widgets/object_canvas.dart';
import 'package:cat/widgets/radon_canvas.dart';
import 'package:cat/widgets/stage_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocaleController.currentLocale.value = null;
    TvPlatform.debugOverrideIsTv = false;
  });

  tearDown(() {
    TvPlatform.debugOverrideIsTv = null;
  });

  group('showAutoPlayButton setting', () {
    test('defaults to false on non-TV and true on Android TV', () async {
      TvPlatform.debugOverrideIsTv = false;
      final nonTvSettings = AppSettings();
      await nonTvSettings.loadPreferences();
      expect(nonTvSettings.showAutoPlayButton, isFalse);

      await nonTvSettings.setShowAutoPlayButton(true);
      expect(nonTvSettings.showAutoPlayButton, isTrue);

      // Persists across reload
      final reloaded = AppSettings();
      await reloaded.loadPreferences();
      expect(reloaded.showAutoPlayButton, isTrue);

      await reloaded.resetDefaults();
      expect(reloaded.showAutoPlayButton, isFalse);

      // Android TV default
      SharedPreferences.setMockInitialValues({});
      TvPlatform.debugOverrideIsTv = true;
      final tvSettings = AppSettings();
      await tvSettings.loadPreferences();
      expect(tvSettings.showAutoPlayButton, isTrue);
    });
  });

  group('DemoChoreographer', () {
    test('drives all stages and steps without errors', () {
      final engine = RadonEngine(p: 25, q: 25);
      addTearDown(engine.dispose);

      for (final stage in demoStages) {
        for (int step = 0; step < stage.instructions.length; step++) {
          DemoChoreographer.prepareStep(
            engine,
            stage.number,
            step,
            onFilterChanged: (_) {},
          );
          for (final t in [0.0, 0.25, 0.5, 0.75, 1.0]) {
            DemoChoreographer.applyFrame(
              engine,
              stage.number,
              step,
              t,
              onFilterChanged: (_) {},
            );
          }
        }
      }

      // Stage 7 should have added multiple phantoms
      expect(engine.phantoms.length, greaterThanOrEqualTo(2));
      expect(engine.filtered, isTrue);
    });
  });

  group('AutoCrawlScrollView', () {
    testWidgets('crawls overflowing text and fires onCrawlComplete', (
      tester,
    ) async {
      bool completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 60,
              width: 300,
              child: AutoCrawlScrollView(
                enabled: true,
                initialPause: const Duration(milliseconds: 100),
                endPause: const Duration(milliseconds: 100),
                pixelsPerSecond: 500,
                onCrawlComplete: () => completed = true,
                child: Column(
                  children: List.generate(
                    12,
                    (i) => Text('Narrative line $i for auto-crawl test'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(completed, isFalse);

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 200));

      expect(completed, isTrue);
    });
  });

  group('Android TV & Auto-Play UI', () {
    testWidgets(
      'Auto-Play button hidden by default on non-TV, shown when enabled in settings',
      (tester) async {
        TvPlatform.debugOverrideIsTv = false;
        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(CatApp(settings: settings));
        await tester.pumpAndSettle();

        expect(find.text('Auto-Play'), findsNothing);

        await settings.setShowAutoPlayButton(true);
        await tester.pumpAndSettle();

        expect(find.text('Auto-Play'), findsOneWidget);

        // Toggle Auto-Play on
        await tester.tap(find.text('Auto-Play'));
        await tester.pump();

        expect(find.text('Pause'), findsOneWidget);
        expect(
          find.textContaining('Overview of Computed Axial Tomography'),
          findsOneWidget,
        );
        expect(find.textContaining("Click 'Next'"), findsNothing);

        // Toggle Auto-Play off
        await tester.tap(find.text('Pause'));
        await tester.pumpAndSettle();
        expect(find.text('Auto-Play'), findsOneWidget);
      },
    );

    testWidgets(
      'Android TV waits 10s with no input then starts Auto-Play automatically',
      (tester) async {
        TvPlatform.debugOverrideIsTv = true;
        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(CatApp(settings: settings));
        await tester.pump();

        expect(find.text('Auto-Play in 10s'), findsOneWidget);
        expect(find.textContaining("Click 'Next'"), findsNothing);

        // Advance 10 seconds with no user input
        await tester.pump(const Duration(seconds: 10));
        await tester.pump();

        expect(find.text('Pause'), findsOneWidget);

        // Stop auto-play before tearing down
        await tester.tap(find.text('Pause'));
        await tester.pump();
      },
    );

    testWidgets(
      'Android TV D-Pad Right cancels 10s countdown and advances step with descriptive narration',
      (tester) async {
        TvPlatform.debugOverrideIsTv = true;
        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(CatApp(settings: settings));
        await tester.pump();

        expect(find.text('Auto-Play in 10s'), findsOneWidget);

        // D-Pad Right advances Stage 1 -> Stage 2 Step 1 and cancels auto-start
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();

        expect(find.text('Auto-Play'), findsOneWidget);
        expect(
          find.textContaining('Stage 2: Object on Left, Data on Right'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Selecting a point (r, θ) in the Sinogram'),
          findsOneWidget,
        );
        expect(find.textContaining('Click or drag'), findsNothing);

        // D-Pad Right again advances to Stage 2 Step 2 (not Stage 3)
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(
          find.textContaining('Sweeping radial distance r (-1 to 1)'),
          findsOneWidget,
        );

        // D-Pad Select toggles Auto-Play on
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pump();
        expect(find.text('Pause'), findsOneWidget);

        // D-Pad Select again pauses Auto-Play
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pump();
        expect(find.text('Auto-Play'), findsOneWidget);
      },
    );

    testWidgets(
      'D-Pad Up navigates focus to toolbar instead of changing stage on Android TV',
      (tester) async {
        TvPlatform.debugOverrideIsTv = true;
        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(CatApp(settings: settings));
        await tester.pump();

        // Advance to Stage 2 via D-Pad Right
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(
          find.textContaining('Stage 2: Object on Left, Data on Right'),
          findsOneWidget,
        );

        // D-Pad Up should NOT jump back to Stage 1; it should move focus to toolbar
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(
          find.textContaining('Stage 2: Object on Left, Data on Right'),
          findsOneWidget,
        );
        final focusedWidget = FocusManager.instance.primaryFocus;
        expect(focusedWidget, isNotNull);
        expect(focusedWidget!.debugLabel, isNot('CanvasStageFocus'));
      },
    );

    testWidgets(
      'Wide 16:9 aspect ratio uses 3-column layout (1/3 text, 1/3 Object, 1/3 Sinogram)',
      (tester) async {
        TvPlatform.debugOverrideIsTv = false;
        tester.view.physicalSize = const Size(1200, 600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final settings = AppSettings();
        await settings.loadPreferences();

        await tester.pumpWidget(CatApp(settings: settings));
        await tester.pumpAndSettle();

        // Advance to Stage 2 so both ObjectCanvas and RadonCanvas are visible
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        final narrativeFinder = find.byType(StageNarrativeCard);
        final objectFinder = find.byType(ObjectCanvas);
        final radonFinder = find.byType(RadonCanvas);

        expect(narrativeFinder, findsOneWidget);
        expect(objectFinder, findsOneWidget);
        expect(radonFinder, findsOneWidget);

        final narrativeCard = tester.widget<StageNarrativeCard>(narrativeFinder);
        expect(narrativeCard.isSidePanel, isTrue);

        final narrativeRect = tester.getRect(narrativeFinder);
        final objectRect = tester.getRect(objectFinder);
        final radonRect = tester.getRect(radonFinder);

        // Arranged left-to-right, each roughly 1/3 of 1200px (~400px)
        expect(narrativeRect.left, lessThan(objectRect.left));
        expect(objectRect.left, lessThan(radonRect.left));
        expect(narrativeRect.width, inInclusiveRange(350, 420));
        expect(objectRect.width, inInclusiveRange(350, 420));
        expect(radonRect.width, inInclusiveRange(350, 420));
      },
    );
  });

  group('Built-in TTS & math normalizer', () {
    test('normalizes math formulas and symbols for English speech', () {
      expect(
        TtsService.normalizeForSpeech('Line: x·cos(θ) + y·sin(θ) = r'),
        'Line: x cosine theta plus y sine theta equals r',
      );
      expect(
        TtsService.normalizeForSpeech('Kernel w_b(l) = b² / (π⁴(1 - 4l²))'),
        'Kernel w sub b of l equals b squared divided by pi to the fourth times 1 minus 4 l squared',
      );
      expect(
        TtsService.normalizeForSpeech('Blur by 1/|r| and ≈ 1.0 inside (0 to 2π)'),
        'Blur by 1 over the absolute value of r and approximately 1.0 inside 0 to 2 pi',
      );
    });

    test('readAloud setting defaults to false on all platforms including TV', () async {
      TvPlatform.debugOverrideIsTv = false;
      final nonTv = AppSettings();
      await nonTv.loadPreferences();
      expect(nonTv.readAloud, isFalse);

      await nonTv.setReadAloud(true);
      expect(nonTv.readAloud, isTrue);

      final reloaded = AppSettings();
      await reloaded.loadPreferences();
      expect(reloaded.readAloud, isTrue);

      await reloaded.resetDefaults();
      expect(reloaded.readAloud, isFalse);

      SharedPreferences.setMockInitialValues({});
      TvPlatform.debugOverrideIsTv = true;
      final tv = AppSettings();
      await tv.loadPreferences();
      expect(tv.readAloud, isFalse);
    });

    test('estimateReadingDuration paces longer text proportionally at ~135 WPM', () {
      final shortDur = DemoChoreographer.estimateReadingDuration(
        'Short step hint.',
        minDuration: const Duration(seconds: 10),
      );
      expect(shortDur, const Duration(seconds: 10));

      final longText = List.filled(90, 'tomography').join(' ');
      final longDur = DemoChoreographer.estimateReadingDuration(longText);
      // 90 words at 135 WPM = 40 seconds
      expect(longDur.inSeconds, 40);
    });

    testWidgets('CatApp speaks normalized narration when readAloud is enabled', (
      tester,
    ) async {
      TvPlatform.debugOverrideIsTv = true;
      final settings = AppSettings();
      await settings.loadPreferences();
      await settings.setReadAloud(true);
      final spoken = <String>[];
      final tts = TtsService()
        ..debugSpeakHandler = (text, locale, onComplete) {
          spoken.add(text);
          onComplete();
        };

      await tester.pumpWidget(CatApp(settings: settings, ttsService: tts));
      await tester.pump();
      await tester.pump();

      expect(spoken, isNotEmpty);
      expect(spoken.first, contains('Computed Axial Tomography'));
      expect(spoken.first, contains('theta'));
      expect(spoken.first, isNot(contains('θ')));

      // Advance to Stage 2 Step 1 -> speaks Stage 2 description + normalized line equation
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump();

      expect(spoken.length, greaterThanOrEqualTo(2));
      expect(
        spoken.last,
        contains('x cosine theta plus y sine theta equals r'),
      );

      // Advance to Stage 2 Step 2 (same stage) -> speaks only step 2 narration
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump();

      expect(spoken.last, startsWith('Step 2 of 3:'));
      expect(spoken.last, contains('negative 1 to 1'));
    });
  });
}
