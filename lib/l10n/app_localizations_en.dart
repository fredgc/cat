// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutAuthor =>
      'Original Java Applet presented as a talk at Ball State University February 26, 1998 by Fred Gylys-Colwell';

  @override
  String get aboutSummary =>
      'An interactive visualization of the Radon Transform, line integrals, sinogram duality, and Frank Natterer’s Filtered Backprojection (FBP).';

  @override
  String get aboutTooltip => 'About';

  @override
  String get addPhantomTooltip => 'Add phantom disk';

  @override
  String get appTitle => 'CAT Scan Demonstration';

  @override
  String get close => 'Close';

  @override
  String get collapseMainTextTooltip => 'Collapse main text';

  @override
  String get colormapClassic => 'Classic (1998 Java)';

  @override
  String get colormapGrayscale => 'Grayscale (Medical CT)';

  @override
  String get colormapInferno => 'Inferno';

  @override
  String get colormapSection => 'Sinogram Colormap';

  @override
  String get colormapViridis => 'Viridis';

  @override
  String get deletePhantomTooltip => 'Delete selected phantom';

  @override
  String get done => 'Done';

  @override
  String get expandMainTextTooltip => 'Expand main text';

  @override
  String get filteredCheckbox => 'Filter';

  @override
  String get filteredCheckboxWide => 'Filtered Sinogram [F]';

  @override
  String get githubButton => 'GitHub (fredgc/cat)';

  @override
  String get graphAxisAngle => 'Angle θ ∈ [0, 2π)';

  @override
  String get graphAxisRadialOffset => 'Radial offset r ∈ [-1, 1]';

  @override
  String get graphAxisRayPath => 'Path along ray s ∈ [-1, 1]';

  @override
  String get graphCanvasSemantics =>
      '1D profile plot showing cross sections and backprojection integral.';

  @override
  String get graphFilteredPrefix => 'Filtered wb * g: ';

  @override
  String get graphLegendFiltered => '— Filtered (Ramp kernel)';

  @override
  String get graphLegendUnfilteredPoint => '— Unfiltered g(θ)';

  @override
  String get graphLegendUnfilteredTheta => '— Unfiltered P_θ(r)';

  @override
  String graphLineTrajectory(String r, String theta, String val) {
    return 'Ray Absorption (Green) | Line (r = $r, θ = $theta) | Total Absorption: $val';
  }

  @override
  String graphPointTrajectory(
    String prefix,
    String x,
    String y,
    String val,
    String status,
  ) {
    return '${prefix}Point Trajectory ($x, $y) | Integral over θ: $val $status';
  }

  @override
  String graphRawValue(String val) {
    return '[Raw: $val]';
  }

  @override
  String get graphSelectPrompt =>
      'Select a point or line to display 1D cross section.';

  @override
  String graphSlineTrajectory(String prefix, String r, String val) {
    return '${prefix}Tangent slice at radius r = $r | Integral: $val';
  }

  @override
  String graphThetaTrajectory(String prefix, String theta, String val) {
    return '${prefix}Projection slice at θ = $theta rad | Integral: $val';
  }

  @override
  String get graphUnfilteredPrefix => 'Unfiltered: ';

  @override
  String get insidePhantom => '(inside phantom)';

  @override
  String get issuesButton => 'Issues';

  @override
  String get keyboardShortcutsList =>
      '• [Enter] / [N]: Advance instruction step or next stage\n• [→]: Next stage\n• [P] / [←]: Previous stage\n• [1] - [7]: Jump to stage 1 through 7\n• [Space]: Play / Pause angle sweep rotation\n• [F]: Toggle filtered reconstruction mode';

  @override
  String get keyboardShortcutsTitle => 'Keyboard Shortcuts:';

  @override
  String get languageAuto => 'Auto (System)';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get modePhantom => 'Phantom';

  @override
  String get modeProbe => 'Probe';

  @override
  String get moreInfoButton => 'More Info';

  @override
  String get next => 'Next';

  @override
  String get nextStepTooltip => 'Next instruction step';

  @override
  String get objectCanvasSemantics =>
      'Object space viewport. Interactive coordinate plane showing X-ray projection lines and phantom.';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get outsidePhantom => '(outside phantom)';

  @override
  String get pauseScan => 'Pause';

  @override
  String get pauseScanWide => 'Pause [Space]';

  @override
  String get playScan => 'Play Scan';

  @override
  String get playScanWide => 'Play Scan [Space]';

  @override
  String get previous => 'Previous';

  @override
  String get previousStepTooltip => 'Previous instruction step';

  @override
  String get privacyPolicyButton => 'Privacy Policy';

  @override
  String get radonCanvasSemantics =>
      'Sinogram radon space viewport. 2D projection data display with angle theta on vertical axis and radial offset r on horizontal axis.';

  @override
  String get replayAnimationCueTooltip => 'Replay animation cue';

  @override
  String get res100Label => '100 (200×200)';

  @override
  String get res100Tooltip => 'Ultra resolution';

  @override
  String get res25Label => '25 (50×50)';

  @override
  String get res25Tooltip => 'Fast performance';

  @override
  String get res50Label => '50 (100×100)';

  @override
  String get res50Tooltip => 'Standard resolution';

  @override
  String get res75Label => '75 (150×150)';

  @override
  String get res75Tooltip => 'High resolution';

  @override
  String get resetDefaults => 'Reset Defaults';

  @override
  String get resolutionSection => 'Sampling Resolution (P × Q)';

  @override
  String get settingsTitle => 'Settings & Display';

  @override
  String get settingsTooltip => 'Settings & Display';

  @override
  String get showGuidesSubtitle =>
      'Display axes and circular bounds on canvases';

  @override
  String get showGuidesTitle => 'Show Coordinate Guides';

  @override
  String get skip => 'Skip';

  @override
  String get skipStageTooltip => 'Skip to next stage';

  @override
  String get stage1Description =>
      'An X-Ray CAT scan (Computed Axial Tomography) non-invasively reconstructs the 2D interior of an object by transmitting X-ray beams through it from all angles θ. Detectors measure transmitted intensity, which by the Beer-Lambert law yields the mathematical line integral of the absorption coefficient f(x, y) along each line L: g(L) = ∫_L f ds. The core tomography challenge is inverting these line integrals to recover the interior.';

  @override
  String get stage1Instruction1 =>
      'Click \'Next\' above to continue to the next stage.';

  @override
  String get stage1NarrowDescription =>
      'A CAT scan reconstructs the 2D interior of an object non-invasively by transmitting X-rays through it at many angles θ. Detectors measure absorbed intensity, yielding the line integral of absorption f(x, y) along each line L: g(L) = ∫_L f ds.';

  @override
  String get stage1NarrowInstruction1 =>
      'Tap \'Next\' above to continue to the next stage.';

  @override
  String get stage1NarrowSubtitle => 'Overview & Radon Transform';

  @override
  String get stage1NarrowTitle => 'Tomography Overview';

  @override
  String get stage1Subtitle => 'Overview & The Radon Transform';

  @override
  String get stage1Title => 'Computed Axial Tomography';

  @override
  String get stage2Description =>
      'Every straight line in 2D space is parameterized by two variables: its signed perpendicular distance r from the origin, and its normal angle θ: x·cos(θ) + y·sin(θ) = r. The left viewport displays physical Object Space (x, y), and the right viewport displays Sinogram Space (r, θ). Each individual point (r, θ) in sinogram space represents a complete straight X-ray line traversing object space.';

  @override
  String get stage2Instruction1 =>
      'Step 1 of 3: Click or drag anywhere in the Sinogram on the right to see the corresponding line x·cos(θ) + y·sin(θ) = r and normal on the left.';

  @override
  String get stage2Instruction2 =>
      'Step 2 of 3: Drag left and right in the Sinogram to vary radial distance r (-1 to 1). Notice how the line translates in Object Space.';

  @override
  String get stage2Instruction3 =>
      'Step 3 of 3: Drag up and down in the Sinogram to vary angle θ (0 to 2π). Notice how the line rotates in Object Space.';

  @override
  String get stage2NarrowDescription =>
      'Every straight line in the plane is parameterized by its signed perpendicular distance r from the origin and normal angle θ: x·cos(θ) + y·sin(θ) = r. A single point (r, θ) in the bottom canvas represents a complete line traversing object space on the top.';

  @override
  String get stage2NarrowInstruction1 =>
      'Step 1 of 3: Click or drag in the Sinogram on the bottom to see the corresponding line and normal on the top.';

  @override
  String get stage2NarrowInstruction2 =>
      'Step 2 of 3: Drag left and right in the Sinogram to vary radial distance r (-1 to 1). Notice the line translation.';

  @override
  String get stage2NarrowInstruction3 =>
      'Step 3 of 3: Drag up and down in the Sinogram to vary angle θ (0 to 2π). Notice the line rotation.';

  @override
  String get stage2NarrowSubtitle => 'Line Equation: x·cos(θ) + y·sin(θ) = r';

  @override
  String get stage2NarrowTitle => 'Object on Top, Data on Bottom';

  @override
  String get stage2Subtitle => 'Line Parameterization: x·cos(θ) + y·sin(θ) = r';

  @override
  String get stage2Title => 'Object on Left, Data on Right';

  @override
  String get stage3Description =>
      'All lines passing through a single fixed point (x, y) satisfy r(θ) = x·cos(θ) + y·sin(θ). As the projection angle θ varies from 0 to 2π, this family of lines forms an exact sinusoidal wave in (r, θ) sinogram space. This duality is fundamental: a point in object space maps to a sinusoid in sinogram space, while a point in sinogram space maps to a line in object space. Clicking the border bars shows lines with constant θ or constant r.';

  @override
  String get stage3Instruction1 =>
      'Step 1 of 3: Click or drag in Object Space on the left to move the probe point and watch its sinusoidal dual curve on the right.';

  @override
  String get stage3Instruction2 =>
      'Step 2 of 3: Click the right border bar in the Sinogram to display a family of parallel lines across all r at fixed angle θ.';

  @override
  String get stage3Instruction3 =>
      'Step 3 of 3: Click the bottom border bar in the Sinogram to view lines tangent to a concentric circle of radius |r|.';

  @override
  String get stage3NarrowDescription =>
      'Every line passing through a fixed point (x, y) satisfies r(θ) = x·cos(θ) + y·sin(θ). As θ varies from 0 to 2π, this family of lines forms an exact sinusoidal wave in (r, θ) space.';

  @override
  String get stage3NarrowInstruction1 =>
      'Step 1 of 3: Click or drag in Object Space on the top to move the probe point and watch its sinusoidal dual curve on the bottom.';

  @override
  String get stage3NarrowInstruction2 =>
      'Step 2 of 3: Click the right border bar in the Sinogram to display a family of parallel lines at fixed angle θ.';

  @override
  String get stage3NarrowInstruction3 =>
      'Step 3 of 3: Click the bottom border bar in the Sinogram to view lines tangent to a circle of radius |r|.';

  @override
  String get stage3NarrowSubtitle => 'Points Trace Sinusoids in Sinogram';

  @override
  String get stage3Subtitle =>
      'Points in Object Space Trace Sinusoids in Sinogram Space';

  @override
  String get stage3Title => 'Point Duality';

  @override
  String get stage4Description =>
      'A phantom object—a circular disk simulating interior structure—is placed in object space. Its X-ray attenuation creates a 2D shadow dataset g(r, θ) called a sinogram. There is faint intensity when an X-ray only skims the disk edge, and strong intensity when it passes through the diameter. Dragging the phantom shifts the amplitude and phase of its sinusoidal shadow band.';

  @override
  String get stage4Instruction1 =>
      'Step 1 of 2: Drag the red phantom disk in Object Space on the left to reposition it.';

  @override
  String get stage4Instruction2 =>
      'Step 2 of 2: Observe how the phantom’s 2D sinogram shadow immediately shifts on the right, encoding its location.';

  @override
  String get stage4NarrowDescription =>
      'A phantom object (circular disk) is placed in object space. Its X-ray projections form a 2D shadow dataset g(r, θ) known as a sinogram. Dragging the phantom shifts its shadow band.';

  @override
  String get stage4NarrowInstruction1 =>
      'Step 1 of 2: Drag the red phantom disk in Object Space on the top to reposition it.';

  @override
  String get stage4NarrowInstruction2 =>
      'Step 2 of 2: Observe how the phantom’s sinogram shadow shifts on the bottom as you drag.';

  @override
  String get stage4NarrowSubtitle => 'Phantom & 2D Sinogram Shadow';

  @override
  String get stage4NarrowTitle => 'Object Shadow';

  @override
  String get stage4Subtitle => 'The Phantom Object & Its 2D Sinogram Shadow';

  @override
  String get stage4Title => 'Object Produces Shadow';

  @override
  String get stage5Description =>
      'The bottom graph displays 1D cross-sections of the sinogram g(r, θ). In particular, examining projections along the sinusoidal curve of a point (x, y) and summing them over all angles θ is called backprojection: ∫₀²π g(x·cos θ + y·sin θ, θ) dθ. If the point lies inside the phantom disk, the integral is large; if outside, it is small. However, unfiltered backprojection blurs features by a 1/|r| point-spread function.';

  @override
  String get stage5Instruction1 =>
      'Step 1 of 4: Drag the probe inside the phantom disk on the left. Notice how the backprojection integral on the bottom graph increases.';

  @override
  String get stage5Instruction2 =>
      'Step 2 of 4: Click anywhere in the Sinogram to select a single X-ray ray. Notice the green pulse showing absorption intensity along that ray.';

  @override
  String get stage5Instruction3 =>
      'Step 3 of 4: Click the right border bar in the Sinogram to view a parallel family of X-rays across all r at fixed angle θ (cyan curve).';

  @override
  String get stage5Instruction4 =>
      'Step 4 of 4: Click \"Play Scan\" or press [Space] to sweep the parallel family across all angles θ, animating the live 1D projection curve.';

  @override
  String get stage5NarrowDescription =>
      'The bottom graph displays the 1D cross section of g(r, θ) along the probe trajectory. Summing these projections over all angles (backprojection) yields a large integral inside the phantom and a smaller integral outside, but unfiltered backprojection produces a blurry 1/|r| image.';

  @override
  String get stage5NarrowInstruction1 =>
      'Step 1 of 4: Drag the probe inside the phantom disk on the top. Notice how the backprojection integral increases.';

  @override
  String get stage5NarrowInstruction2 =>
      'Step 2 of 4: Click in the Sinogram to select a single ray. Notice the green pulse showing absorption intensity along that ray.';

  @override
  String get stage5NarrowInstruction3 =>
      'Step 3 of 4: Click the right border bar in the Sinogram to view a parallel family of X-rays at fixed angle θ (cyan curve).';

  @override
  String get stage5NarrowInstruction4 =>
      'Step 4 of 4: Tap \"Play Scan\" to sweep the parallel family across all angles θ, animating the live 1D projection curve.';

  @override
  String get stage5NarrowSubtitle => '1D Profiles & Backprojection';

  @override
  String get stage5NarrowTitle => 'Cross Section';

  @override
  String get stage5Subtitle => '1D Profiles & Unfiltered Backprojection';

  @override
  String get stage5Title => 'Cross Section of Data';

  @override
  String get stage6Description =>
      'To remove the 1/|r| blur, projections are filtered before backprojection (Filtered Backprojection, FBP). Convolving each projection with Frank Natterer’s discrete ramp filter kernel w_b(l) = b² / (π⁴(1 - 4l²)) acts like an edge-sharpening derivative filter that adds negative side lobes. When backprojected, these negative lobes cancel the smearing exactly, yielding precise interior attenuation: ≈ 1.0 inside the phantom disk and ≈ 0.0 outside.';

  @override
  String get stage6Instruction1 =>
      'Step 1 of 3: Check the bottom graph for the parallel family: the orange curve shows the filtered result with sharp negative lobes that cancel blur.';

  @override
  String get stage6Instruction2 =>
      'Step 2 of 3: Click \"Play Scan\" or press [Space] to watch the filtered projections dynamically sweep as the projection angle rotates.';

  @override
  String get stage6Instruction3 =>
      'Step 3 of 3: Click probe points in Object Space. Notice that filtered backprojection reconstructs exact interior attenuation: ≈ 1.0 inside and ≈ 0.0 outside.';

  @override
  String get stage6NarrowDescription =>
      'High-pass filtering the projections with Frank Natterer’s discrete filter kernel w_b(l) = b² / (π⁴(1 - 4l²)) sharpens the sinogram. Backprojecting the filtered data reconstructs the exact interior attenuation values: ≈ 1.0 inside the phantom and ≈ 0.0 outside.';

  @override
  String get stage6NarrowInstruction1 =>
      'Step 1 of 3: The bottom graph displays the orange filtered curve with sharp negative lobes that cancel out blur.';

  @override
  String get stage6NarrowInstruction2 =>
      'Step 2 of 3: Tap \"Play Scan\" to watch the filtered projections dynamically sweep as the projection angle rotates.';

  @override
  String get stage6NarrowInstruction3 =>
      'Step 3 of 3: Tap probe points in Object Space. Filtered backprojection reconstructs exact attenuation: ≈ 1.0 inside and ≈ 0.0 outside.';

  @override
  String get stage6NarrowSubtitle => 'Filtered Backprojection (FBP)';

  @override
  String get stage6NarrowTitle => 'Filtered Reconstruction';

  @override
  String get stage6Subtitle =>
      'Filtered Backprojection (FBP) with Natterer Ramp Kernel';

  @override
  String get stage6Title => 'Filtered Data Reconstruction';

  @override
  String get stage7Description =>
      'In Free Play mode, design your own scenes using multiple phantom disks. Add disks with \"+\", drag them into position, and observe how each disk contributes an additive sinusoidal band to the sinogram. Use Filtered Backprojection to reconstruct your custom scenes and verify interior densities.';

  @override
  String get stage7Instruction1 =>
      'Step 1 of 3: Tap \"+ Add\" in the top-right of Object Space to create additional phantom disks. Select and drag disks to position them anywhere inside the circle.';

  @override
  String get stage7Instruction2 =>
      'Step 2 of 3: Inspect the Sinogram. Notice how each phantom generates its own sinusoidal trace, and overlapping areas sum linearly.';

  @override
  String get stage7Instruction3 =>
      'Step 3 of 3: Switch to \"Probe\" mode in Object Space to test point backprojections. Toggle the Filter [F] to observe how negative lobes reconstruct each individual phantom.';

  @override
  String get stage7NarrowDescription =>
      'Design custom scenes with multiple phantom disks. Use \"+\" to add disks, drag them into position, and explore their additive sinograms and filtered backprojection reconstruction.';

  @override
  String get stage7NarrowInstruction1 =>
      'Step 1 of 3: Tap \"+ Add\" in Object Space to create phantom disks. Drag them into position inside the circle.';

  @override
  String get stage7NarrowInstruction2 =>
      'Step 2 of 3: Inspect the Sinogram to see how multiple phantoms sum linearly in Radon space.';

  @override
  String get stage7NarrowInstruction3 =>
      'Step 3 of 3: Switch to \"Probe\" mode and toggle Filter [F] to reconstruct your custom phantoms.';

  @override
  String get stage7NarrowSubtitle => 'Multi-Phantom Sandbox';

  @override
  String get stage7NarrowTitle => 'Free Play';

  @override
  String get stage7Subtitle =>
      'Construct Multi-Phantom Scenes and Explore Reconstruction';

  @override
  String get stage7Title => 'Free Play & Custom Phantoms';

  @override
  String stageIndicator(int stageNumber) {
    return 'Stage $stageNumber of 7';
  }

  @override
  String stageTitle(int stageNumber, String title) {
    return 'Stage $stageNumber: $title';
  }

  @override
  String get switchLanguageTooltip => 'Switch language';

  @override
  String get termsOfServiceButton => 'Terms of Service';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSection => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String unableToLoadDocument(String title) {
    return 'Unable to load $title document.';
  }

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get websiteButton => 'www.gchouse.org';

  @override
  String get showAutoPlayTitle => 'Show Auto-Play button';

  @override
  String get showAutoPlaySubtitle =>
      'Show an Auto-Play toggle for hands-free animated presentation';

  @override
  String get autoPlayLabel => 'Auto-Play';

  @override
  String get autoPlayPauseLabel => 'Pause';

  @override
  String get autoPlayTooltip => 'Toggle hands-free Auto-Play presentation';

  @override
  String autoPlayStartingIn(int seconds) {
    return 'Auto-Play in ${seconds}s';
  }

  @override
  String get stage1AutoInstruction1 =>
      'Overview of Computed Axial Tomography and how X-ray line integrals encode interior structure.';

  @override
  String get stage2AutoInstruction1 =>
      'Step 1 of 3: Selecting a point (r, θ) in the Sinogram displays the corresponding line x·cos(θ) + y·sin(θ) = r and its normal.';

  @override
  String get stage2AutoInstruction2 =>
      'Step 2 of 3: Sweeping radial distance r (-1 to 1) in the Sinogram translates the line across Object Space.';

  @override
  String get stage2AutoInstruction3 =>
      'Step 3 of 3: Sweeping angle θ (0 to 2π) in the Sinogram rotates the line around Object Space.';

  @override
  String get stage3AutoInstruction1 =>
      'Step 1 of 3: Moving the probe point (x, y) in Object Space traces its changing sinusoidal dual curve in the Sinogram.';

  @override
  String get stage3AutoInstruction2 =>
      'Step 2 of 3: Sweeping constant angle θ displays a family of parallel X-ray lines across all r.';

  @override
  String get stage3AutoInstruction3 =>
      'Step 3 of 3: Sweeping constant radial distance r displays lines tangent to a concentric circle of radius |r|.';

  @override
  String get stage4AutoInstruction1 =>
      'Step 1 of 2: Moving the red phantom disk across Object Space repositions the interior object.';

  @override
  String get stage4AutoInstruction2 =>
      'Step 2 of 2: Watch the 2D sinogram shadow shift in amplitude and phase as the phantom moves.';

  @override
  String get stage5AutoInstruction1 =>
      'Step 1 of 4: Moving the probe point into and out of the phantom disk shows the backprojection integral rise inside and drop outside.';

  @override
  String get stage5AutoInstruction2 =>
      'Step 2 of 4: Sweeping a single X-ray ray across the Sinogram highlights absorption intensity along that ray.';

  @override
  String get stage5AutoInstruction3 =>
      'Step 3 of 4: Viewing a parallel family of X-rays at fixed angle θ plots the 1D projection profile (cyan curve).';

  @override
  String get stage5AutoInstruction4 =>
      'Step 4 of 4: Sweeping the parallel X-ray family across all angles θ animates the live 1D projection profile.';

  @override
  String get stage6AutoInstruction1 =>
      'Step 1 of 3: The orange curve shows the ramp-filtered projection with sharp negative side lobes that cancel blur.';

  @override
  String get stage6AutoInstruction2 =>
      'Step 2 of 3: Sweeping the filtered parallel projections across all angles θ shows how edge sharpening tracks the phantom.';

  @override
  String get stage6AutoInstruction3 =>
      'Step 3 of 3: Probing inside and outside the phantom shows filtered backprojection reconstructing ≈ 1.0 inside and ≈ 0.0 outside.';

  @override
  String get stage7AutoInstruction1 =>
      'Step 1 of 3: Adding multiple phantom disks demonstrates how complex interior scenes are built.';

  @override
  String get stage7AutoInstruction2 =>
      'Step 2 of 3: Moving a phantom disk shows how each disk adds its own sinusoidal band linearly to the Sinogram.';

  @override
  String get stage7AutoInstruction3 =>
      'Step 3 of 3: Probing the multi-phantom scene with Filtered Backprojection reconstructs each disk\'s interior density.';

  @override
  String get readAloudTitle => 'Read narration aloud';

  @override
  String get readAloudSubtitle =>
      'Use device Text-to-Speech to read stage text and step descriptions';
}
