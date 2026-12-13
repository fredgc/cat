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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'l10n/l10n_extension.dart';
import 'models/demo_choreographer.dart';
import 'models/radon_engine.dart';
import 'my_app.dart';
import 'platform_tv.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'services/tts_service.dart';
import 'settings.dart';
import 'web_cache.dart';
import 'widgets/about_dialog.dart';
import 'widgets/graph_canvas.dart';
import 'widgets/interaction_cue_overlay.dart';
import 'widgets/object_canvas.dart';
import 'widgets/radon_canvas.dart';
import 'widgets/stage_stepper.dart';

export 'my_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    unawaited(() async {
      try {
        final info = await PackageInfo.fromPlatform();
        final ver = info.buildNumber.isNotEmpty
            ? '${info.version}+${info.buildNumber}'
            : info.version;
        await checkServerVersionAndReload(ver);
      } catch (_) {}
    }());
  }
  await TvPlatform.detect();
  await LocaleController.initialize();
  runApp(const CatApp());
}

class CatScanHomePage extends StatefulWidget {
  final AppSettings? settings;
  final TtsService? ttsService;

  const CatScanHomePage({super.key, this.settings, this.ttsService});

  @override
  State<CatScanHomePage> createState() => _CatScanHomePageState();
}

class _CatScanHomePageState extends State<CatScanHomePage>
    with TickerProviderStateMixin {
  static const Duration _tvAutoStartDelay = Duration(seconds: 10);
  static const Duration _autoPlayDwellDuration = Duration(milliseconds: 2500);

  int _currentStageIndex = 0;
  int _currentInstructionStep = 0;
  bool _cueDismissed = false;
  bool _filtered = false;
  bool _isAutoPlaying = false;
  bool _stepAnimationDone = false;
  bool _stepCrawlDone = false;
  bool _stepSpeechDone = true;
  int _lastSpokenStageIndex = -1;
  bool _lastReadAloudSetting = false;
  int? _tvAutoStartSecondsRemaining;
  Timer? _tvIdleTimer;
  Timer? _autoPlayAdvanceTimer;
  late final AppSettings _settings;
  late final TtsService _tts;
  bool _ownsTts = false;
  late RadonEngine _engine;
  late final AnimationController _rotationController;
  late final AnimationController _demoController;
  final FocusNode _canvasFocusNode = FocusNode(debugLabel: 'CanvasStageFocus');
  int _lastResolution = 50;

  bool get _isAutoMode => _isAutoPlaying || TvPlatform.isAndroidTv;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings ?? AppSettings();
    _ownsTts = widget.ttsService == null;
    _tts = widget.ttsService ?? TtsService();
    _lastResolution = _settings.resolution;
    _lastReadAloudSetting = _settings.readAloud;
    _engine = RadonEngine(p: _settings.p, q: _settings.q);
    _settings.addListener(_onSettingsChanged);
    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..addListener(() {
            if (_rotationController.isAnimating) {
              final int thetaIdx =
                  (_rotationController.value * _engine.numAngles).floor() %
                  _engine.numAngles;
              if (thetaIdx != _engine.probeThetaIndex) {
                _engine.setProbeTheta(thetaIdx);
              }
            }
          });
    _demoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )
      ..addListener(_onDemoTick)
      ..addStatusListener(_onDemoStatusChanged);

    _applyStageConfig(_currentStageIndex);

    if (TvPlatform.isAndroidTv) {
      _startTvAutoStartCountdown();
      _poseStepForTv();
    }
    if (_settings.readAloud) {
      _speakCurrentNarration(forceIncludeDescription: true);
    }
  }

  /// Poses a static representative frame for the current step on Android TV
  /// when Auto-Play is paused (no continuous animation or scrolling).
  void _poseStepForTv() {
    _demoController.stop();
    if (_rotationController.isAnimating) {
      _rotationController.stop();
    }
    DemoChoreographer.prepareStep(
      _engine,
      currentStage.number,
      _currentInstructionStep,
      onFilterChanged: (val) {
        if (_filtered != val && mounted) {
          setState(() {
            _filtered = val;
          });
        }
      },
    );
    DemoChoreographer.applyFrame(
      _engine,
      currentStage.number,
      _currentInstructionStep,
      0.25,
      onFilterChanged: (val) {
        if (_filtered != val && mounted) {
          setState(() {
            _filtered = val;
          });
        }
      },
    );
  }

  void _speakCurrentNarration({bool forceIncludeDescription = false}) {
    if (!_settings.readAloud) {
      _stepSpeechDone = true;
      unawaited(_tts.stop());
      _maybeScheduleAutoAdvance();
      return;
    }

    _stepSpeechDone = false;
    final int targetStageIdx = _currentStageIndex;
    final int targetStepIdx = _currentInstructionStep;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_settings.readAloud) return;
      if (targetStageIdx != _currentStageIndex ||
          targetStepIdx != _currentInstructionStep) {
        return;
      }
      final stage = currentStage;
      final bool isWide = MediaQuery.sizeOf(context).width > 700;
      final bool includeDesc =
          forceIncludeDescription || _lastSpokenStageIndex != targetStageIdx;
      _lastSpokenStageIndex = targetStageIdx;

      final String hint = _isAutoMode
          ? stage.autoInteractionHintFor(
              context: context,
              stepIndex: targetStepIdx,
            )
          : stage.interactionHintFor(
              context: context,
              isWide: isWide,
              stepIndex: targetStepIdx,
            );

      final String textToSpeak = includeDesc
          ? '${stage.titleFor(context: context, isWide: isWide)}. '
                '${stage.descriptionFor(context: context, isWide: isWide)} $hint'
          : hint;

      final String langCode = Localizations.localeOf(context).languageCode;
      unawaited(
        _tts.speak(
          textToSpeak,
          languageCode: langCode,
          onComplete: () {
            if (!mounted) return;
            if (targetStageIdx == _currentStageIndex &&
                targetStepIdx == _currentInstructionStep) {
              _stepSpeechDone = true;
              _maybeScheduleAutoAdvance();
            }
          },
        ),
      );
    });
  }

  void _onDemoTick() {
    if (!_demoController.isAnimating) return;
    DemoChoreographer.applyFrame(
      _engine,
      currentStage.number,
      _currentInstructionStep,
      _demoController.value,
      onFilterChanged: (val) {
        if (_filtered != val && mounted) {
          setState(() {
            _filtered = val;
          });
        }
      },
    );
  }

  void _onDemoStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _stepAnimationDone = true;
      if (_isAutoPlaying && mounted) {
        _demoController.repeat();
      }
      _maybeScheduleAutoAdvance();
    }
  }

  void _startTvAutoStartCountdown() {
    _tvIdleTimer?.cancel();
    _tvAutoStartSecondsRemaining = _tvAutoStartDelay.inSeconds;
    _tvIdleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final int remaining = (_tvAutoStartSecondsRemaining ?? 1) - 1;
      if (remaining <= 0) {
        timer.cancel();
        _tvIdleTimer = null;
        setState(() {
          _tvAutoStartSecondsRemaining = null;
        });
        _startAutoPlay();
      } else {
        setState(() {
          _tvAutoStartSecondsRemaining = remaining;
        });
      }
    });
  }

  void _cancelTvAutoStartCountdown() {
    if (_tvIdleTimer != null || _tvAutoStartSecondsRemaining != null) {
      _tvIdleTimer?.cancel();
      _tvIdleTimer = null;
      if (mounted) {
        setState(() {
          _tvAutoStartSecondsRemaining = null;
        });
      }
    }
  }

  void _onUserInteraction() {
    _cancelTvAutoStartCountdown();
  }

  void _startStepChoreography() {
    _autoPlayAdvanceTimer?.cancel();
    _autoPlayAdvanceTimer = null;
    _stepAnimationDone = false;
    _stepCrawlDone = false;

    if (_rotationController.isAnimating) {
      _rotationController.stop();
    }

    DemoChoreographer.prepareStep(
      _engine,
      currentStage.number,
      _currentInstructionStep,
      onFilterChanged: (val) {
        if (_filtered != val && mounted) {
          setState(() {
            _filtered = val;
          });
        }
      },
    );

    _demoController.duration = DemoChoreographer.stepDuration(
      currentStage.number,
      _currentInstructionStep,
    );
    _demoController.reset();
    _demoController.forward();
  }

  void _onTextCrawlComplete() {
    _stepCrawlDone = true;
    _maybeScheduleAutoAdvance();
  }

  void _maybeScheduleAutoAdvance() {
    if (!_isAutoPlaying || !mounted) return;
    if (!_stepAnimationDone || !_stepCrawlDone || !_stepSpeechDone) return;
    if (_autoPlayAdvanceTimer != null) return;

    _autoPlayAdvanceTimer = Timer(_autoPlayDwellDuration, () {
      _autoPlayAdvanceTimer = null;
      if (!mounted || !_isAutoPlaying) return;
      _advanceAutoPlayStep();
    });
  }

  void _advanceAutoPlayStep() {
    final int instructionCount = currentStage.instructions.length;
    if (_currentInstructionStep < instructionCount - 1) {
      setState(() {
        _currentInstructionStep++;
        _cueDismissed = true;
      });
      _startStepChoreography();
      _speakCurrentNarration();
    } else if (_currentStageIndex < demoStages.length - 1) {
      setState(() {
        _currentStageIndex++;
        _currentInstructionStep = 0;
        _cueDismissed = true;
        _applyStageConfig(_currentStageIndex);
      });
      _startStepChoreography();
      _speakCurrentNarration(forceIncludeDescription: true);
    } else {
      // Loop back to Stage 1 for continuous kiosk/TV presentation.
      setState(() {
        _currentStageIndex = 0;
        _currentInstructionStep = 0;
        _cueDismissed = true;
        _applyStageConfig(0);
      });
      _startStepChoreography();
      _speakCurrentNarration(forceIncludeDescription: true);
    }
  }

  void _startAutoPlay() {
    _cancelTvAutoStartCountdown();
    if (_isAutoPlaying) return;
    setState(() {
      _isAutoPlaying = true;
      _cueDismissed = true;
    });
    _startStepChoreography();
  }

  void _stopAutoPlay() {
    _cancelTvAutoStartCountdown();
    _autoPlayAdvanceTimer?.cancel();
    _autoPlayAdvanceTimer = null;
    _demoController.stop();
    if (_rotationController.isAnimating) {
      _rotationController.stop();
    }
    unawaited(_tts.stop());
    if (!_isAutoPlaying) return;
    setState(() {
      _isAutoPlaying = false;
    });
  }

  void _toggleAutoPlay() {
    if (_isAutoPlaying) {
      _stopAutoPlay();
    } else {
      _startAutoPlay();
    }
  }

  void _onSettingsChanged() {
    if (_settings.resolution != _lastResolution) {
      _lastResolution = _settings.resolution;
      final oldMode = _engine.probeMode;
      final oldX = _engine.probeX;
      final oldY = _engine.probeY;
      final phantoms = _engine.phantoms;
      _engine.dispose();
      _engine = RadonEngine(
        p: _settings.p,
        q: _settings.q,
        phantoms: phantoms,
        initialFiltered: _filtered,
        initialProbeMode: oldMode,
      );
      if (oldMode == ProbeMode.point) {
        _engine.setProbePoint(oldX, oldY);
      }
      setState(() {});
    } else {
      if (_settings.readAloud != _lastReadAloudSetting) {
        _lastReadAloudSetting = _settings.readAloud;
        if (_settings.readAloud) {
          _speakCurrentNarration(forceIncludeDescription: true);
        } else {
          unawaited(_tts.stop());
          _stepSpeechDone = true;
          _maybeScheduleAutoAdvance();
        }
      }
      if (!_settings.showAutoPlayButton && _isAutoPlaying) {
        _stopAutoPlay();
      } else {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _tvIdleTimer?.cancel();
    _autoPlayAdvanceTimer?.cancel();
    _settings.removeListener(_onSettingsChanged);
    if (_ownsTts) {
      _tts.dispose();
    } else {
      unawaited(_tts.stop());
    }
    _rotationController.dispose();
    _demoController.dispose();
    _canvasFocusNode.dispose();
    _engine.dispose();
    super.dispose();
  }

  KeyEventResult _handleCanvasKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final bool isTv = TvPlatform.isAndroidTv;
    if (key == LogicalKeyboardKey.arrowRight) {
      if (isTv) {
        _advanceStepOrStage();
      } else {
        _nextStage();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (isTv) {
        _prevStepOrStage();
      } else {
        _prevStage();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _advanceStepOrStage();
      return KeyEventResult.handled;
    }
    if (isTv &&
        (key == LogicalKeyboardKey.select ||
            key == LogicalKeyboardKey.gameButtonA)) {
      _toggleAutoPlay();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  StageData get currentStage => demoStages[_currentStageIndex];

  void _applyStageConfig(int index) {
    final int stageNum = index + 1;
    switch (stageNum) {
      case 1:
        _filtered = false;
        _engine.setProbeMode(ProbeMode.none);
        _engine.setFiltered(false);
        _engine.setObjectInteractionMode(ObjectInteractionMode.probe);
        break;
      case 2:
        _filtered = false;
        _engine.setProbeSinogram(_engine.q, 0);
        _engine.setFiltered(false);
        _engine.setObjectInteractionMode(ObjectInteractionMode.probe);
        break;
      case 3:
        _filtered = false;
        _engine.setProbePoint(0.2, 0.3);
        _engine.setFiltered(false);
        _engine.setObjectInteractionMode(ObjectInteractionMode.probe);
        break;
      case 4:
        _filtered = false;
        _engine.setProbeMode(ProbeMode.none);
        _engine.setFiltered(false);
        _engine.setObjectInteractionMode(ObjectInteractionMode.phantom);
        break;
      case 5:
        _filtered = false;
        _engine.setProbePoint(-0.4, -0.4);
        _engine.setFiltered(false);
        _engine.setObjectInteractionMode(ObjectInteractionMode.probe);
        break;
      case 6:
        _filtered = true;
        _engine.setProbePoint(0.2, 0.3);
        _engine.setFiltered(true);
        _engine.setObjectInteractionMode(ObjectInteractionMode.probe);
        break;
      case 7:
        _filtered = true;
        _engine.setProbePoint(0.2, 0.3);
        _engine.setFiltered(true);
        _engine.setObjectInteractionMode(ObjectInteractionMode.phantom);
        break;
    }
  }

  void _nextStage() {
    _onUserInteraction();
    if (_currentStageIndex < demoStages.length - 1) {
      _setStage(_currentStageIndex + 1);
    }
  }

  void _prevStage() {
    _onUserInteraction();
    if (_currentStageIndex > 0) {
      _setStage(_currentStageIndex - 1);
    }
  }

  void _prevStepOrStage() {
    _onUserInteraction();
    if (_currentInstructionStep > 0) {
      setState(() {
        _currentInstructionStep--;
        _cueDismissed = false;
      });
      if (_isAutoPlaying) {
        _startStepChoreography();
      } else if (TvPlatform.isAndroidTv) {
        _poseStepForTv();
      }
      _speakCurrentNarration();
    } else if (_currentStageIndex > 0) {
      final int prevStageIndex = _currentStageIndex - 1;
      final int prevInstructionCount =
          demoStages[prevStageIndex].instructions.length;
      if (_rotationController.isAnimating) {
        _rotationController.stop();
      }
      setState(() {
        _currentStageIndex = prevStageIndex;
        _currentInstructionStep = prevInstructionCount > 0
            ? prevInstructionCount - 1
            : 0;
        _cueDismissed = false;
        _applyStageConfig(prevStageIndex);
      });
      if (_isAutoPlaying) {
        _startStepChoreography();
      } else if (TvPlatform.isAndroidTv) {
        _poseStepForTv();
      }
      _speakCurrentNarration(forceIncludeDescription: true);
    }
  }

  void _advanceStepOrStage() {
    _onUserInteraction();
    final int instructionCount = currentStage.instructions.length;
    if (_currentInstructionStep < instructionCount - 1) {
      setState(() {
        _currentInstructionStep++;
        _cueDismissed = false;
      });
      if (_isAutoPlaying) {
        _startStepChoreography();
      } else if (TvPlatform.isAndroidTv) {
        _poseStepForTv();
      }
      _speakCurrentNarration();
    } else {
      _nextStage();
    }
  }

  void _setStage(int index) {
    _onUserInteraction();
    if (index >= 0 && index < demoStages.length) {
      if (_rotationController.isAnimating) {
        _rotationController.stop();
      }
      setState(() {
        _currentStageIndex = index;
        _currentInstructionStep = 0;
        _cueDismissed = false;
        _applyStageConfig(index);
      });
      if (_isAutoPlaying) {
        _startStepChoreography();
      } else if (TvPlatform.isAndroidTv) {
        _poseStepForTv();
      }
      _speakCurrentNarration(forceIncludeDescription: true);
    }
  }

  void _toggleRotation() {
    setState(() {
      if (_rotationController.isAnimating) {
        _rotationController.stop();
      } else {
        if (_engine.probeMode != ProbeMode.theta) {
          _engine.setProbeTheta(_engine.probeThetaIndex);
        }
        _rotationController.repeat();
        _cueDismissed = true;
      }
    });
  }

  void _toggleFiltered() {
    setState(() {
      _filtered = !_filtered;
      _engine.setFiltered(_filtered);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stage = currentStage;
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width > 700;
    final bool isTv = TvPlatform.isAndroidTv;
    final bool isThreeColumn =
        isTv || (size.width >= 900 && size.width / size.height >= 1.45);

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _onUserInteraction(),
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.mediaPlayPause): () {
            if (_settings.showAutoPlayButton || isTv) {
              _toggleAutoPlay();
            }
          },
          const SingleActivator(LogicalKeyboardKey.mediaPlay): () {
            if (_settings.showAutoPlayButton || isTv) {
              _startAutoPlay();
            }
          },
          const SingleActivator(LogicalKeyboardKey.mediaPause): () {
            if (_settings.showAutoPlayButton || isTv) {
              _stopAutoPlay();
            }
          },
          const SingleActivator(LogicalKeyboardKey.mediaTrackNext):
              _advanceStepOrStage,
          const SingleActivator(LogicalKeyboardKey.mediaTrackPrevious):
              _prevStepOrStage,
          const SingleActivator(LogicalKeyboardKey.keyP): _prevStage,
          const SingleActivator(LogicalKeyboardKey.keyN): _advanceStepOrStage,
          const SingleActivator(LogicalKeyboardKey.digit1): () => _setStage(0),
          const SingleActivator(LogicalKeyboardKey.digit2): () => _setStage(1),
          const SingleActivator(LogicalKeyboardKey.digit3): () => _setStage(2),
          const SingleActivator(LogicalKeyboardKey.digit4): () => _setStage(3),
          const SingleActivator(LogicalKeyboardKey.digit5): () => _setStage(4),
          const SingleActivator(LogicalKeyboardKey.digit6): () => _setStage(5),
          const SingleActivator(LogicalKeyboardKey.digit7): () => _setStage(6),
          const SingleActivator(LogicalKeyboardKey.numpad1): () => _setStage(0),
          const SingleActivator(LogicalKeyboardKey.numpad2): () => _setStage(1),
          const SingleActivator(LogicalKeyboardKey.numpad3): () => _setStage(2),
          const SingleActivator(LogicalKeyboardKey.numpad4): () => _setStage(3),
          const SingleActivator(LogicalKeyboardKey.numpad5): () => _setStage(4),
          const SingleActivator(LogicalKeyboardKey.numpad6): () => _setStage(5),
          const SingleActivator(LogicalKeyboardKey.numpad7): () => _setStage(6),
          const SingleActivator(LogicalKeyboardKey.space): _toggleRotation,
          const SingleActivator(LogicalKeyboardKey.keyF): _toggleFiltered,
        },
        child: Scaffold(
          appBar: AppBar(
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                context.l10n.stageTitle(
                  stage.number,
                  stage.titleFor(context: context, isWide: isWide),
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            actions: [
              Row(
                children: [
                  Checkbox(
                    value: _filtered,
                    onChanged: (val) {
                      final bool newVal = val ?? false;
                      setState(() {
                        _filtered = newVal;
                        _engine.setFiltered(newVal);
                      });
                    },
                  ),
                  Text(
                    isWide
                        ? context.l10n.filteredCheckboxWide
                        : context.l10n.filteredCheckbox,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              PopupMenuButton<Locale>(
                icon: const Icon(Icons.language_rounded),
                tooltip: context.l10n.switchLanguageTooltip,
                initialValue:
                    LocaleController.currentLocale.value ??
                    LocaleController.autoLocale,
                onSelected: (loc) => LocaleController.setLocale(loc),
                itemBuilder: (context) => [
                  CheckedPopupMenuItem<Locale>(
                    value: LocaleController.autoLocale,
                    checked: LocaleController.currentLocale.value == null,
                    child: Text(context.l10n.languageAuto),
                  ),
                  ...LocaleController.supportedLocales.map(
                    (locale) => CheckedPopupMenuItem<Locale>(
                      value: locale,
                      checked:
                          LocaleController.currentLocale.value?.languageCode ==
                          locale.languageCode,
                      child: Text(LocaleController.languageDisplayName(locale)),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: context.l10n.settingsTooltip,
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => SettingsDialog(settings: _settings),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.help_outline),
                tooltip: context.l10n.aboutTooltip,
                onPressed: () {
                  showAppAboutDialog(context);
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            minimum: isTv
                ? const EdgeInsets.symmetric(horizontal: 48, vertical: 27)
                : EdgeInsets.zero,
            child: Builder(
              builder: (context) {
                final activeInstruction = stage.instructions.isNotEmpty
                    ? stage.instructions[_currentInstructionStep.clamp(
                        0,
                        stage.instructions.length - 1,
                      )]
                    : null;
                final currentTarget =
                    activeInstruction?.target ?? InstructionTarget.none;
                final currentGesture =
                    activeInstruction?.gesture ?? InstructionGesture.tap;
                final targetPos =
                    activeInstruction?.normalizedPosition ??
                    (currentTarget == InstructionTarget.phantomDisk
                        ? Offset(_engine.phantom.x, _engine.phantom.y)
                        : null);

                return Column(
                  children: [
                    // Stage navigation stepper and narrative card
                    StageStepper(
                      currentStageIndex: _currentStageIndex,
                      onStageSelected: _setStage,
                      onPrev:
                          (_currentStageIndex > 0 ||
                              _currentInstructionStep > 0)
                          ? _prevStepOrStage
                          : null,
                      onNext:
                          (_currentStageIndex < demoStages.length - 1 ||
                              _currentInstructionStep <
                                  stage.instructions.length - 1)
                          ? _advanceStepOrStage
                          : null,
                      onSkipStage: _currentStageIndex < demoStages.length - 1
                          ? _nextStage
                          : null,
                      isWide: isWide,
                      currentInstructionStep: _currentInstructionStep,
                      onInstructionStepChanged: (step) {
                        _onUserInteraction();
                        setState(() {
                          _currentInstructionStep = step;
                          _cueDismissed = false;
                        });
                        if (_isAutoPlaying) {
                          _startStepChoreography();
                        } else if (TvPlatform.isAndroidTv) {
                          _poseStepForTv();
                        }
                        _speakCurrentNarration();
                      },
                      onReplayCue: () {
                        setState(() {
                          _cueDismissed = false;
                        });
                      },
                      showAutoPlayButton: _settings.showAutoPlayButton,
                      isAutoPlaying: _isAutoPlaying,
                      isAutoMode: _isAutoMode,
                      autoPlayCountdownSeconds: _tvAutoStartSecondsRemaining,
                      onToggleAutoPlay: _toggleAutoPlay,
                      onTextCrawlComplete: _onTextCrawlComplete,
                      isTvLayout: isTv,
                      showNarrativeCard: !isThreeColumn,
                    ),

                    // Main viewport area (focusable so D-Pad Up navigates to toolbar)
                    Expanded(
                      child: Focus(
                        focusNode: _canvasFocusNode,
                        autofocus: true,
                        onKeyEvent: _handleCanvasKeyEvent,
                        child: Builder(
                          builder: (context) {
                            final showPhantom = stage.number >= 4;
                            final showSinogram = stage.number >= 4;
                            final bool verticalControls = !isWide;
                            final double objectUnitMargin = verticalControls
                                ? ObjectCanvas.compactUnitMargin
                                : ObjectCanvas.unitMargin;

                            final objectView = Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: InteractionCueOverlay(
                                currentTarget: currentTarget,
                                matchingTargets: const {
                                  InstructionTarget.objectCanvas,
                                  InstructionTarget.phantomDisk,
                                },
                                gesture: currentGesture,
                                isDismissed: _cueDismissed || _isAutoMode,
                                targetNormalizedPos: targetPos,
                                dragAxis: activeInstruction?.dragAxis,
                                unitMargin: objectUnitMargin,
                                onDismiss: () =>
                                    setState(() => _cueDismissed = true),
                                child: ObjectCanvas(
                                  engine: _engine,
                                  showPhantom: showPhantom,
                                  showGuides: _settings.showGuides,
                                  verticalControls: verticalControls,
                                ),
                              ),
                            );

                            final radonView = Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: InteractionCueOverlay(
                                currentTarget: currentTarget,
                                matchingTargets: const {
                                  InstructionTarget.radonCanvas,
                                  InstructionTarget.radonThetaBar,
                                  InstructionTarget.radonRBar,
                                },
                                gesture: currentGesture,
                                isDismissed: _cueDismissed || _isAutoMode,
                                dragAxis: activeInstruction?.dragAxis,
                                onDismiss: () =>
                                    setState(() => _cueDismissed = true),
                                child: RadonCanvas(
                                  engine: _engine,
                                  showSinogram: showSinogram,
                                  colormap: _settings.colormap,
                                ),
                              ),
                            );

                            final Widget? graphView = stage.number >= 5
                                ? GraphCanvas(
                                    engine: _engine,
                                    height: isWide ? 130 : 152,
                                    isRotating: _rotationController.isAnimating,
                                    onToggleRotation: _toggleRotation,
                                    currentTarget: currentTarget,
                                    isCueDismissed:
                                        _cueDismissed || _isAutoMode,
                                    onDismissCue: () =>
                                        setState(() => _cueDismissed = true),
                                  )
                                : null;

                            // 3-column wide/TV layout: 1/3 narrative box + 1/3 Object + 1/3 Sinogram
                            if (isThreeColumn) {
                              final Widget sideNarrative = StageNarrativeCard(
                                currentStageIndex: _currentStageIndex,
                                activeInstructionIndex: _currentInstructionStep,
                                isWide: true,
                                isExpanded: true,
                                onStepSelected: (step) {
                                  _onUserInteraction();
                                  setState(() {
                                    _currentInstructionStep = step;
                                    _cueDismissed = false;
                                  });
                                  if (_isAutoPlaying) {
                                    _startStepChoreography();
                                  } else if (TvPlatform.isAndroidTv) {
                                    _poseStepForTv();
                                  }
                                  _speakCurrentNarration();
                                },
                                onReplayCue: () {
                                  setState(() {
                                    _cueDismissed = false;
                                  });
                                },
                                isAutoPlaying: _isAutoPlaying,
                                isAutoMode: _isAutoMode,
                                onTextCrawlComplete: _onTextCrawlComplete,
                                isTvLayout: isTv,
                                isSidePanel: true,
                              );

                              final Widget rightGraphs = Column(
                                children: [
                                  Expanded(
                                    child: stage.number == 1
                                        ? Center(
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                maxWidth: 600,
                                                maxHeight: 600,
                                              ),
                                              child: objectView,
                                            ),
                                          )
                                        : Row(
                                            children: [
                                              Expanded(child: objectView),
                                              const VerticalDivider(width: 1),
                                              Expanded(child: radonView),
                                            ],
                                          ),
                                  ),
                                  ?graphView,
                                ],
                              );

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(flex: 1, child: sideNarrative),
                                  Expanded(flex: 2, child: rightGraphs),
                                ],
                              );
                            }

                            // Narrow and standard 2-column wide layouts
                            Widget canvasArea;
                            if (stage.number == 1) {
                              canvasArea = Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 600,
                                    maxHeight: 600,
                                  ),
                                  child: objectView,
                                ),
                              );
                            } else if (isWide) {
                              canvasArea = Row(
                                children: [
                                  Expanded(child: objectView),
                                  const VerticalDivider(width: 1),
                                  Expanded(child: radonView),
                                ],
                              );
                            } else {
                              canvasArea = Column(
                                children: [
                                  Expanded(child: objectView),
                                  const Divider(height: 1),
                                  Expanded(child: radonView),
                                ],
                              );
                            }

                            return Column(
                              children: [
                                Expanded(child: canvasArea),
                                ?graphView,
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
