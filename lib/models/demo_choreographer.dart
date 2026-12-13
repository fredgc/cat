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

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'phantom.dart';
import 'radon_engine.dart';

/// Choreographs automated probe and phantom motions for each (stage, step) pair.
///
/// Used in Android TV and Auto-Play presentation mode so viewers can watch
/// every concept demonstrated without manually clicking or dragging.
class DemoChoreographer {
  /// Estimates comfortable reading time for [text] at [wordsPerMinute]
  /// (default ~135 WPM for technical math text on a TV screen).
  static Duration estimateReadingDuration(
    String text, {
    int wordsPerMinute = 135,
    Duration minDuration = const Duration(seconds: 10),
  }) {
    final int wordCount = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    if (wordCount == 0) return minDuration;
    final int estimatedMs = ((wordCount * 60000) / wordsPerMinute).round();
    final int minMs = minDuration.inMilliseconds;
    return Duration(milliseconds: estimatedMs < minMs ? minMs : estimatedMs);
  }

  /// Returns the animation cycle duration for a given 1-based [stageNumber]
  /// and 0-based [stepIndex].
  static Duration stepDuration(int stageNumber, int stepIndex) {
    switch (stageNumber) {
      case 1:
        return const Duration(seconds: 7);
      case 2:
        return stepIndex == 0
            ? const Duration(seconds: 6)
            : const Duration(seconds: 8);
      case 3:
        return const Duration(seconds: 8);
      case 4:
        return const Duration(seconds: 7);
      case 5:
        return stepIndex == 3
            ? const Duration(seconds: 10)
            : const Duration(seconds: 8);
      case 6:
        return stepIndex == 1
            ? const Duration(seconds: 10)
            : const Duration(seconds: 8);
      case 7:
        return const Duration(seconds: 9);
      default:
        return const Duration(seconds: 7);
    }
  }

  /// Ensures the engine starts from a clean state for [stageNumber] / [stepIndex].
  static void prepareStep(
    RadonEngine engine,
    int stageNumber,
    int stepIndex, {
    required ValueChanged<bool> onFilterChanged,
  }) {
    // Keep a single default phantom for stages 1..6.
    if (stageNumber < 7) {
      while (engine.phantoms.length > 1) {
        engine.selectPhantom(engine.phantoms.length - 1);
        engine.removeSelectedPhantom();
      }
      engine.selectPhantom(0);
      engine.setPhantom(const PhantomDisk(), 0);
    } else if (stepIndex == 0) {
      while (engine.phantoms.length > 1) {
        engine.selectPhantom(engine.phantoms.length - 1);
        engine.removeSelectedPhantom();
      }
      engine.selectPhantom(0);
      engine.setPhantom(const PhantomDisk(x: -0.25, y: 0.15, radius: 0.2), 0);
    }

    final bool shouldFilter = stageNumber >= 6;
    if (engine.filtered != shouldFilter) {
      engine.setFiltered(shouldFilter);
      onFilterChanged(shouldFilter);
    }
  }

  /// Applies normalized progress [t] in `[0.0, 1.0]` for [stageNumber] / [stepIndex].
  static void applyFrame(
    RadonEngine engine,
    int stageNumber,
    int stepIndex,
    double t, {
    required ValueChanged<bool> onFilterChanged,
  }) {
    final double clampedT = t.clamp(0.0, 1.0);
    final double angle = clampedT * 2.0 * math.pi;

    switch (stageNumber) {
      case 1:
        // Overview stage: keep Object Space clean.
        if (engine.probeMode != ProbeMode.none) {
          engine.setProbeMode(ProbeMode.none);
        }
        break;

      case 2:
        switch (stepIndex) {
          case 0:
            // Highlight a few representative (r, theta) points.
            final double r = 0.25 + 0.18 * math.sin(angle);
            final double theta = math.pi * 0.25 + 0.35 * math.cos(angle);
            engine.setProbeSinogram(
              engine.indexForR(r),
              engine.indexForTheta(theta),
            );
            break;
          case 1:
            // Sweep radial distance r (-0.8 .. 0.8) at fixed theta.
            final double r = 0.8 * math.sin(angle);
            engine.setProbeSinogram(
              engine.indexForR(r),
              engine.indexForTheta(math.pi * 0.25),
            );
            break;
          default:
            // Sweep angle theta (0 .. 2*pi) at fixed r = 0.35.
            engine.setProbeSinogram(
              engine.indexForR(0.35),
              engine.indexForTheta(angle),
            );
            break;
        }
        break;

      case 3:
        switch (stepIndex) {
          case 0:
            // Move probe point in a smooth Lissajous curve in Object Space.
            final double px = 0.55 * math.cos(angle);
            final double py = 0.45 * math.sin(2.0 * angle);
            engine.setProbePoint(px, py);
            break;
          case 1:
            // Constant angle theta: parallel family sweeping across all angles.
            engine.setProbeTheta(engine.indexForTheta(angle));
            break;
          default:
            // Constant radial distance r: tangent circle lines.
            final double r = 0.72 * math.sin(angle);
            engine.setProbeR(engine.indexForR(r));
            break;
        }
        break;

      case 4:
        // Reposition the phantom disk smoothly so its sinogram shadow shifts.
        engine.setObjectInteractionMode(ObjectInteractionMode.phantom);
        if (engine.probeMode != ProbeMode.none) {
          engine.setProbeMode(ProbeMode.none);
        }
        final double dx = 0.42 * math.cos(angle);
        final double dy = 0.36 * math.sin(angle);
        engine.setPhantomPosition(dx, dy, 0);
        break;

      case 5:
        switch (stepIndex) {
          case 0:
            // Move probe from outside into the phantom center and back out.
            final double px = engine.phantom.x + 0.55 * math.cos(angle);
            final double py = engine.phantom.y + 0.45 * math.sin(angle);
            engine.setProbePoint(px.clamp(-0.85, 0.85), py.clamp(-0.85, 0.85));
            break;
          case 1:
            // Sweep a single ray across the phantom in sinogram space.
            final double r = 0.75 * math.sin(angle);
            engine.setProbeSinogram(
              engine.indexForR(r),
              engine.indexForTheta(math.pi * 0.3),
            );
            break;
          case 2:
            // Fixed-angle parallel family with gentle angle drift.
            final double theta = math.pi * 0.25 + 0.3 * math.sin(angle);
            engine.setProbeTheta(engine.indexForTheta(theta));
            break;
          default:
            // Full continuous rotation sweep across all angles theta.
            engine.setProbeTheta(engine.indexForTheta(angle));
            break;
        }
        break;

      case 6:
        if (!engine.filtered) {
          engine.setFiltered(true);
          onFilterChanged(true);
        }
        switch (stepIndex) {
          case 0:
            // Filtered parallel family highlighting negative side lobes.
            final double theta = math.pi * 0.25 + 0.25 * math.sin(angle);
            engine.setProbeTheta(engine.indexForTheta(theta));
            break;
          case 1:
            // Full filtered rotation sweep across all angles theta.
            engine.setProbeTheta(engine.indexForTheta(angle));
            break;
          default:
            // Alternate probing inside (~1.0) and outside (~0.0) the phantom.
            final double phase = (clampedT * 2.0) % 1.0;
            final bool inside = phase < 0.5;
            if (inside) {
              engine.setProbePoint(engine.phantom.x, engine.phantom.y);
            } else {
              engine.setProbePoint(-0.55, -0.5);
            }
            break;
        }
        break;

      case 7:
        switch (stepIndex) {
          case 0:
            // Progressively add a 2nd and 3rd phantom disk.
            engine.setObjectInteractionMode(ObjectInteractionMode.phantom);
            if (clampedT >= 0.3 && engine.phantoms.length < 2) {
              engine.addPhantom(
                const PhantomDisk(x: 0.35, y: -0.25, radius: 0.16),
              );
            }
            if (clampedT >= 0.65 && engine.phantoms.length < 3) {
              engine.addPhantom(
                const PhantomDisk(x: 0.1, y: 0.42, radius: 0.13),
              );
            }
            break;
          case 1:
            // Ensure at least 2 disks and move the second disk to show superposition.
            engine.setObjectInteractionMode(ObjectInteractionMode.phantom);
            if (engine.phantoms.length < 2) {
              engine.addPhantom(
                const PhantomDisk(x: 0.35, y: -0.25, radius: 0.16),
              );
            }
            engine.selectPhantom(1);
            final double nx = 0.35 + 0.28 * math.cos(angle);
            final double ny = -0.25 + 0.28 * math.sin(angle);
            engine.setPhantomPosition(
              nx.clamp(-0.7, 0.7),
              ny.clamp(-0.7, 0.7),
              1,
            );
            break;
          default:
            // Probe across the multi-phantom scene with filter toggle.
            engine.setObjectInteractionMode(ObjectInteractionMode.probe);
            if (engine.phantoms.length < 2) {
              engine.addPhantom(
                const PhantomDisk(x: 0.35, y: -0.25, radius: 0.16),
              );
            }
            final bool wantFiltered = clampedT >= 0.3;
            if (engine.filtered != wantFiltered) {
              engine.setFiltered(wantFiltered);
              onFilterChanged(wantFiltered);
            }
            final double targetX =
                engine.phantoms[0].x +
                (engine.phantoms[1].x - engine.phantoms[0].x) *
                    (0.5 - 0.5 * math.cos(angle));
            final double targetY =
                engine.phantoms[0].y +
                (engine.phantoms[1].y - engine.phantoms[0].y) *
                    (0.5 - 0.5 * math.cos(angle));
            engine.setProbePoint(targetX, targetY);
            break;
        }
        break;
    }
  }
}
