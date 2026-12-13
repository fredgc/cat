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

import 'package:flutter/material.dart';

/// A [SingleChildScrollView] that automatically crawls vertically when [enabled]
/// is `true` and its content overflows the viewport.
///
/// Designed for Android TV / hands-free presentation mode so viewers can read
/// long narrative blocks without manual scrolling.
class AutoCrawlScrollView extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  /// Enables automatic slow vertical crawling when content overflows.
  final bool enabled;

  /// When `true`, loops back to the top after pausing at the bottom.
  final bool loop;

  /// Changing [contentKey] resets scroll position to the top and restarts crawl.
  final Object? contentKey;

  /// Pause duration at the top before beginning to scroll down.
  final Duration initialPause;

  /// Pause duration at the bottom before completing or looping.
  final Duration endPause;

  /// Vertical crawl speed in logical pixels per second (upper bound when
  /// [targetReadingDuration] is provided).
  final double pixelsPerSecond;

  /// Optional target total reading duration for the current content.
  ///
  /// When set, overflowing text paces its scroll duration to match this
  /// reading time (never faster than [pixelsPerSecond]), and non-overflowing
  /// text waits this duration before calling [onCrawlComplete].
  final Duration? targetReadingDuration;

  /// Called once a full top-to-bottom read cycle finishes (or after
  /// [targetReadingDuration] if the content does not overflow).
  final VoidCallback? onCrawlComplete;

  const AutoCrawlScrollView({
    super.key,
    required this.child,
    this.padding,
    this.enabled = false,
    this.loop = false,
    this.contentKey,
    this.initialPause = const Duration(milliseconds: 3500),
    this.endPause = const Duration(milliseconds: 3500),
    this.pixelsPerSecond = 14.0,
    this.targetReadingDuration,
    this.onCrawlComplete,
  });

  @override
  State<AutoCrawlScrollView> createState() => _AutoCrawlScrollViewState();
}

class _AutoCrawlScrollViewState extends State<AutoCrawlScrollView> {
  final ScrollController _controller = ScrollController();
  Timer? _phaseTimer;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _scheduleCrawlStart();
    }
  }

  @override
  void didUpdateWidget(covariant AutoCrawlScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool contentChanged = oldWidget.contentKey != widget.contentKey;
    final bool enabledChanged = oldWidget.enabled != widget.enabled;

    if (contentChanged || enabledChanged) {
      _cancelCrawl();
      if (_controller.hasClients) {
        if (contentChanged) {
          _controller.jumpTo(0.0);
        } else if (!widget.enabled) {
          // Freeze any active scroll animation in place when paused.
          _controller.jumpTo(_controller.offset);
        }
      }
      if (widget.enabled) {
        _scheduleCrawlStart();
      }
    }
  }

  @override
  void dispose() {
    _cancelCrawl();
    _controller.dispose();
    super.dispose();
  }

  void _cancelCrawl() {
    _generation++;
    _phaseTimer?.cancel();
    _phaseTimer = null;
  }

  void _scheduleCrawlStart() {
    final int gen = ++_generation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || gen != _generation || !widget.enabled) return;
      _runCycle(gen);
    });
  }

  void _runCycle(int gen) {
    if (!mounted || gen != _generation || !widget.enabled) return;
    if (!_controller.hasClients) return;

    final double maxExtent = _controller.position.maxScrollExtent;
    if (maxExtent <= 1.0) {
      final Duration? readWait = widget.targetReadingDuration;
      if (readWait != null && readWait > Duration.zero) {
        _phaseTimer?.cancel();
        _phaseTimer = Timer(readWait, () {
          if (!mounted || gen != _generation || !widget.enabled) return;
          widget.onCrawlComplete?.call();
        });
      } else {
        widget.onCrawlComplete?.call();
      }
      return;
    }

    final double remaining = (maxExtent - _controller.offset).clamp(
      0.0,
      maxExtent,
    );
    if (remaining <= 1.0) {
      widget.onCrawlComplete?.call();
      return;
    }

    _phaseTimer?.cancel();
    _phaseTimer = Timer(widget.initialPause, () async {
      if (!mounted || gen != _generation || !widget.enabled) return;
      if (!_controller.hasClients) return;

      final double target = _controller.position.maxScrollExtent;
      final double dist = (target - _controller.offset).clamp(0.0, target);
      if (dist <= 1.0) {
        widget.onCrawlComplete?.call();
        return;
      }

      final int speedDurationMs = ((dist / widget.pixelsPerSecond) * 1000)
          .round();
      int durationMs = speedDurationMs;
      if (widget.targetReadingDuration != null && target > 0) {
        final double remainingFraction = (dist / target).clamp(0.0, 1.0);
        final int totalReadingScrollMs =
            widget.targetReadingDuration!.inMilliseconds -
            widget.initialPause.inMilliseconds -
            widget.endPause.inMilliseconds;
        final int readingScrollMs = (totalReadingScrollMs * remainingFraction)
            .round();
        if (readingScrollMs > durationMs) {
          durationMs = readingScrollMs;
        }
      }
      durationMs = durationMs.clamp(1000, 90000);

      try {
        await _controller.animateTo(
          target,
          duration: Duration(milliseconds: durationMs),
          curve: Curves.linear,
        );
      } catch (_) {
        return;
      }

      if (!mounted || gen != _generation || !widget.enabled) return;

      _phaseTimer = Timer(widget.endPause, () {
        if (!mounted || gen != _generation || !widget.enabled) return;
        widget.onCrawlComplete?.call();
        if (widget.loop && mounted && gen == _generation && widget.enabled) {
          _runCycle(gen);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      padding: widget.padding,
      child: widget.child,
    );
  }
}
