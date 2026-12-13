// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get aboutAuthor =>
      'Ursprüngliches Java-Applet, vorgestellt als Vortrag an der Ball State University am 26. Februar 1998 von Fred Gylys-Colwell';

  @override
  String get aboutSummary =>
      'Eine interaktive Visualisierung der Radon-Transformation, Linienintegrale, Sinogramm-Dualität und Frank Natterers gefilterter Rückprojektion (FBP).';

  @override
  String get aboutTooltip => 'Über';

  @override
  String get addPhantomTooltip => 'Phantomscheibe hinzufügen';

  @override
  String get appTitle => 'Computertomographie-Demonstration';

  @override
  String get close => 'Schließen';

  @override
  String get collapseMainTextTooltip => 'Haupttext einklappen';

  @override
  String get colormapClassic => 'Klassisch (1998 Java)';

  @override
  String get colormapGrayscale => 'Graustufen (Medizinische CT)';

  @override
  String get colormapInferno => 'Inferno';

  @override
  String get colormapSection => 'Sinogramm-Farbtabelle';

  @override
  String get colormapViridis => 'Viridis';

  @override
  String get deletePhantomTooltip => 'Ausgewähltes Phantom löschen';

  @override
  String get done => 'Fertig';

  @override
  String get expandMainTextTooltip => 'Haupttext ausklappen';

  @override
  String get filteredCheckbox => 'Filter';

  @override
  String get filteredCheckboxWide => 'Gefiltertes Sinogramm [F]';

  @override
  String get githubButton => 'GitHub (fredgc/cat)';

  @override
  String get graphAxisAngle => 'Winkel θ ∈ [0, 2π)';

  @override
  String get graphAxisRadialOffset => 'Radialer Abstand r ∈ [-1, 1]';

  @override
  String get graphAxisRayPath => 'Weg entlang Strahl s ∈ [-1, 1]';

  @override
  String get graphCanvasSemantics =>
      '1D-Profildiagramm mit Querschnitten und Rückprojektionsintegral.';

  @override
  String get graphFilteredPrefix => 'Gefiltert wb * g: ';

  @override
  String get graphLegendFiltered => '— Gefiltert (Rampenkern)';

  @override
  String get graphLegendUnfilteredPoint => '— Ungefiltert g(θ)';

  @override
  String get graphLegendUnfilteredTheta => '— Ungefiltert P_θ(r)';

  @override
  String graphLineTrajectory(String r, String theta, String val) {
    return 'Strahlabsorption (Grün) | Linie (r = $r, θ = $theta) | Gesamtabsorption: $val';
  }

  @override
  String graphPointTrajectory(
    String prefix,
    String x,
    String y,
    String val,
    String status,
  ) {
    return '${prefix}Punkttrajektorie ($x, $y) | Integral über θ: $val $status';
  }

  @override
  String graphRawValue(String val) {
    return '[Roh: $val]';
  }

  @override
  String get graphSelectPrompt =>
      'Wählen Sie einen Punkt oder eine Linie aus, um den 1D-Querschnitt anzuzeigen.';

  @override
  String graphSlineTrajectory(String prefix, String r, String val) {
    return '${prefix}Tangentialer Schnitt bei Radius r = $r | Integral: $val';
  }

  @override
  String graphThetaTrajectory(String prefix, String theta, String val) {
    return '${prefix}Projektionsschnitt bei θ = $theta rad | Integral: $val';
  }

  @override
  String get graphUnfilteredPrefix => 'Ungefiltert: ';

  @override
  String get insidePhantom => '(innerhalb des Phantoms)';

  @override
  String get issuesButton => 'Probleme';

  @override
  String get keyboardShortcutsList =>
      '• [Enter] / [N]: Anleitungsschritt oder nächste Stufe\n• [→]: Nächste Stufe\n• [P] / [←]: Vorherige Stufe\n• [1] - [7]: Zu Stufe 1 bis 7 springen\n• [Leertaste]: Winkelrotations-Scan abspielen / pausieren\n• [F]: Gefilterten Rekonstruktionsmodus umschalten';

  @override
  String get keyboardShortcutsTitle => 'Tastaturkürzel:';

  @override
  String get languageAuto => 'Automatisch (System)';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get modePhantom => 'Phantom';

  @override
  String get modeProbe => 'Sonde';

  @override
  String get moreInfoButton => 'Weitere Informationen';

  @override
  String get next => 'Weiter';

  @override
  String get nextStepTooltip => 'Nächster Anleitungsschritt';

  @override
  String get objectCanvasSemantics =>
      'Objektraum. Interaktive Koordinatenebene, die Röntgenprojektionslinien und das Phantom zeigt.';

  @override
  String get openInBrowser => 'Im Browser öffnen';

  @override
  String get outsidePhantom => '(außerhalb des Phantoms)';

  @override
  String get pauseScan => 'Pause';

  @override
  String get pauseScanWide => 'Pause [Leertaste]';

  @override
  String get playScan => 'Scan starten';

  @override
  String get playScanWide => 'Scan starten [Leertaste]';

  @override
  String get previous => 'Zurück';

  @override
  String get previousStepTooltip => 'Vorheriger Anleitungsschritt';

  @override
  String get privacyPolicyButton => 'Datenschutzerklärung';

  @override
  String get radonCanvasSemantics =>
      'Radon-Sinogramm-Raum. Zeigt 2D-Projektionsdaten mit Winkel Theta auf der vertikalen Achse und radialem Abstand r auf der horizontalen Achse.';

  @override
  String get replayAnimationCueTooltip => 'Animationshinweis wiederholen';

  @override
  String get res100Label => '100 (200×200)';

  @override
  String get res100Tooltip => 'Ultra-Auflösung';

  @override
  String get res25Label => '25 (50×50)';

  @override
  String get res25Tooltip => 'Schnelle Leistung';

  @override
  String get res50Label => '50 (100×100)';

  @override
  String get res50Tooltip => 'Standardauflösung';

  @override
  String get res75Label => '75 (150×150)';

  @override
  String get res75Tooltip => 'Hohe Auflösung';

  @override
  String get resetDefaults => 'Auf Standard zurücksetzen';

  @override
  String get resolutionSection => 'Abtastauflösung (P × Q)';

  @override
  String get settingsTitle => 'Einstellungen & Anzeige';

  @override
  String get settingsTooltip => 'Einstellungen & Anzeige';

  @override
  String get showGuidesSubtitle =>
      'Achsen und Kreisgrenzen auf den Leinwänden anzeigen';

  @override
  String get showGuidesTitle => 'Koordinatenhilfslinien anzeigen';

  @override
  String get skip => 'Überspringen';

  @override
  String get skipStageTooltip => 'Zur nächsten Stufe springen';

  @override
  String get stage1Description =>
      'Ein Röntgen-Computertomograph (CT) rekonstruiert das 2D-Innere eines Objekts nichtinvasiv, indem er Röntgenstrahlen aus allen Winkeln θ durch das Objekt sendet. Detektoren messen die übertragene Intensität, die nach dem Beer-Lambertschen Gesetz das Linienintegral des Absorptionskoeffizienten f(x, y) entlang jeder Linie L ergibt: g(L) = ∫_L f ds.';

  @override
  String get stage1Instruction1 =>
      'Klicken Sie oben auf „Weiter“, um zur nächsten Stufe fortzufahren.';

  @override
  String get stage1NarrowDescription =>
      'Ein CT rekonstruiert das 2D-Innere eines Objekts nichtinvasiv, indem er Röntgenstrahlen aus vielen Winkeln θ durchstrahlt. Detektoren messen die absorbierte Intensität und erzeugen das Linienintegral f(x, y): g(L) = ∫_L f ds.';

  @override
  String get stage1NarrowInstruction1 =>
      'Tippen Sie oben auf „Weiter“, um zur nächsten Stufe fortzufahren.';

  @override
  String get stage1NarrowSubtitle => 'Überblick & Radon-Transformation';

  @override
  String get stage1NarrowTitle => 'CT-Überblick';

  @override
  String get stage1Subtitle => 'Überblick und die Radon-Transformation';

  @override
  String get stage1Title => 'Computertomographie';

  @override
  String get stage2Description =>
      'Jede gerade Linie im 2D-Raum wird durch zwei Variablen parametrisiert: ihren vorzeichenbehafteten senkrechten Abstand r vom Ursprung und ihren Normalenwinkel θ: x·cos(θ) + y·sin(θ) = r. Das linke Fenster zeigt den physikalischen Objektraum (x, y) und das rechte Fenster den Sinogrammraum (r, θ). Jeder einzelne Punkt (r, θ) im Sinogrammraum repräsentiert eine vollständige Röntgenlinie durch den Objektraum.';

  @override
  String get stage2Instruction1 =>
      'Schritt 1 von 3: Klicken oder ziehen Sie im Sinogramm rechts, um die entsprechende Linie x·cos(θ) + y·sin(θ) = r und ihre Normale links anzuzeigen.';

  @override
  String get stage2Instruction2 =>
      'Schritt 2 von 3: Ziehen Sie im Sinogramm nach links und rechts, um den radialen Abstand r (-1 bis 1) zu variieren. Beobachten Sie die Linienverschiebung.';

  @override
  String get stage2Instruction3 =>
      'Schritt 3 von 3: Ziehen Sie im Sinogramm nach oben und unten, um den Winkel θ (0 bis 2π) zu variieren. Beobachten Sie die Liniendrehung.';

  @override
  String get stage2NarrowDescription =>
      'Jede gerade Linie wird durch r und θ parametrisiert: x·cos(θ) + y·sin(θ) = r. Ein Punkt (r, θ) unten stellt eine vollständige Linie oben dar.';

  @override
  String get stage2NarrowInstruction1 =>
      'Schritt 1 von 3: Klicken oder ziehen Sie im Sinogramm unten, um die Linie oben anzuzeigen.';

  @override
  String get stage2NarrowInstruction2 =>
      'Schritt 2 von 3: Ziehen Sie horizontal, um den radialen Abstand r zu variieren.';

  @override
  String get stage2NarrowInstruction3 =>
      'Schritt 3 von 3: Ziehen Sie vertikal, um den Winkel θ zu variieren.';

  @override
  String get stage2NarrowSubtitle => 'Liniengleichung: x·cos(θ) + y·sin(θ) = r';

  @override
  String get stage2NarrowTitle => 'Objekt oben, Daten unten';

  @override
  String get stage2Subtitle =>
      'Linienparametrisierung: x·cos(θ) + y·sin(θ) = r';

  @override
  String get stage2Title => 'Objekt links, Daten rechts';

  @override
  String get stage3Description =>
      'Alle Linien, die durch einen einzelnen festen Punkt (x, y) verlaufen, erfüllen r(θ) = x·cos(θ) + y·sin(θ). Wenn der Projektionswinkel θ von 0 bis 2π variiert, bildet diese Linienfamilie eine exakte Sinuskurve im Sinogrammraum (r, θ). Diese Dualität ist grundlegend: Ein Punkt im Objektraum entspricht einer Sinuskurve im Sinogrammraum, während ein Punkt im Sinogrammraum einer Linie im Objektraum entspricht.';

  @override
  String get stage3Instruction1 =>
      'Schritt 1 von 3: Klicken oder ziehen Sie im Objektraum links, um den Punkt zu verschieben und seine duale Sinuskurve rechts zu beobachten.';

  @override
  String get stage3Instruction2 =>
      'Schritt 2 von 3: Klicken Sie auf die rechte Randleiste im Sinogramm, um parallele Linien bei festem Winkel θ anzuzeigen.';

  @override
  String get stage3Instruction3 =>
      'Schritt 3 von 3: Klicken Sie auf die untere Randleiste im Sinogramm, um Tangenten an einen Kreis mit Radius |r| anzuzeigen.';

  @override
  String get stage3NarrowDescription =>
      'Alle Linien durch einen festen Punkt (x, y) erfüllen r(θ) = x·cos(θ) + y·sin(θ) und bilden eine Sinuswelle im Raum (r, θ).';

  @override
  String get stage3NarrowInstruction1 =>
      'Schritt 1 von 3: Klicken oder ziehen Sie im Objektraum oben und beobachten Sie die Sinuskurve unten.';

  @override
  String get stage3NarrowInstruction2 =>
      'Schritt 2 von 3: Klicken Sie auf den rechten Rand für parallele Linien.';

  @override
  String get stage3NarrowInstruction3 =>
      'Schritt 3 von 3: Klicken Sie auf den unteren Rand für Tangentenlinien.';

  @override
  String get stage3NarrowSubtitle => 'Punkte erzeugen Sinuskurven im Sinogramm';

  @override
  String get stage3Subtitle =>
      'Punkte im Objektraum zeichnen Sinuskurven im Sinogrammraum';

  @override
  String get stage3Title => 'Punktdualität';

  @override
  String get stage4Description =>
      'Ein Phantomobjekt – eine kreisförmige Scheibe, die eine interne Struktur simuliert – befindet sich im Objektraum. Seine Röntgendämpfung erzeugt einen 2D-Schattendatensatz g(r, θ), der als Sinogramm bezeichnet wird. Wenn Sie das Phantom verschieben, ändern sich Amplitude und Phase seines Sinusschattens.';

  @override
  String get stage4Instruction1 =>
      'Schritt 1 von 2: Ziehen Sie die rote Phantomscheibe im Objektraum links, um ihre Position zu verändern.';

  @override
  String get stage4Instruction2 =>
      'Schritt 2 von 2: Beobachten Sie, wie sich der 2D-Schatten des Phantoms im Sinogramm rechts sofort verschiebt.';

  @override
  String get stage4NarrowDescription =>
      'Ein Phantomobjekt (Kreisscheibe) im Objektraum erzeugt einen 2D-Schattendatensatz g(r, θ), das Sinogramm.';

  @override
  String get stage4NarrowInstruction1 =>
      'Schritt 1 von 2: Ziehen Sie die Phantomscheibe oben, um ihre Position zu verändern.';

  @override
  String get stage4NarrowInstruction2 =>
      'Schritt 2 von 2: Beobachten Sie die Schattenverschiebung im Sinogramm unten.';

  @override
  String get stage4NarrowSubtitle => 'Phantom und 2D-Sinogrammschatten';

  @override
  String get stage4NarrowTitle => 'Objektschatten';

  @override
  String get stage4Subtitle =>
      'Das Phantomobjekt und sein 2D-Sinogrammschatten';

  @override
  String get stage4Title => 'Objekt wirft Schatten';

  @override
  String get stage5Description =>
      'Das untere Diagramm zeigt 1D-Querschnitte des Sinogramms g(r, θ). Die Summation der Projektionen entlang der Sinuskurve eines Punktes über alle Winkel θ heißt Rückprojektion: ∫₀²π g(x·cos θ + y·sin θ, θ) dθ. Liegt der Punkt im Phantom, ist das Integral groß; liegt er außerhalb, ist es klein. Die ungefilterte Rückprojektion verschmiert jedoch Details mit 1/|r|.';

  @override
  String get stage5Instruction1 =>
      'Schritt 1 von 4: Ziehen Sie die Sonde in die Phantomscheibe links. Beobachten Sie, wie das Rückprojektionsintegral im unteren Diagramm ansteigt.';

  @override
  String get stage5Instruction2 =>
      'Schritt 2 von 4: Klicken Sie irgendwo ins Sinogramm, um einen einzelnen Röntgenstrahl auszuwählen. Beachten Sie den grünen Impuls der Absorptionsintensität entlang dieses Strahls.';

  @override
  String get stage5Instruction3 =>
      'Schritt 3 von 4: Klicken Sie auf die rechte Randleiste im Sinogramm, um eine parallele Strahlenfamilie über alle r bei festem Winkel θ anzuzeigen (cyanfarbene Kurve).';

  @override
  String get stage5Instruction4 =>
      'Schritt 4 von 4: Klicken Sie auf „Scan starten“ oder drücken Sie [Leertaste], um die parallele Familie über alle Winkel θ zu schwenken und die 1D-Projektionskurve zu animieren.';

  @override
  String get stage5NarrowDescription =>
      'Das Diagramm unten zeigt 1D-Querschnitte von g(r, θ). Die Rückprojektion ergibt innerhalb des Phantoms ein großes Integral, führt aber ungefiltert zu 1/|r|-Unschärfe.';

  @override
  String get stage5NarrowInstruction1 =>
      'Schritt 1 von 4: Ziehen Sie die Sonde in die Phantomscheibe oben. Beobachten Sie den Anstieg des Integrals.';

  @override
  String get stage5NarrowInstruction2 =>
      'Schritt 2 von 4: Klicken Sie ins Sinogramm für einen einzelnen Strahl. Beachten Sie den grünen Absorptionsimpuls.';

  @override
  String get stage5NarrowInstruction3 =>
      'Schritt 3 von 4: Klicken Sie auf die rechte Randleiste im Sinogramm für parallele Strahlen bei festem Winkel θ (cyanfarbene Kurve).';

  @override
  String get stage5NarrowInstruction4 =>
      'Schritt 4 von 4: Tippen Sie auf „Scan starten“, um die parallele Familie über alle Winkel θ zu schwenken.';

  @override
  String get stage5NarrowSubtitle => '1D-Profile & Rückprojektion';

  @override
  String get stage5NarrowTitle => 'Datenquerschnitt';

  @override
  String get stage5Subtitle => '1D-Profile und ungefilterte Rückprojektion';

  @override
  String get stage5Title => 'Datenquerschnitt';

  @override
  String get stage6Description =>
      'Um die 1/|r|-Unschärfe zu eliminieren, werden die Projektionen vor der Rückprojektion gefiltert (Gefilterte Rückprojektion, FBP). Die Faltung jeder Projektion mit Frank Natterers diskretem Rampenkern w_b(l) = b² / (π⁴(1 - 4l²)) wirkt als kantenverstärkender Filter mit negativen Nebenkeulen, die die Unschärfe exakt aufheben: ≈ 1.0 innerhalb des Phantoms und ≈ 0.0 außerhalb.';

  @override
  String get stage6Instruction1 =>
      'Schritt 1 von 3: Betrachten Sie das untere Diagramm der parallelen Familie: Die orange Kurve zeigt das gefilterte Ergebnis mit scharfen negativen Nebenkeulen gegen Unschärfe.';

  @override
  String get stage6Instruction2 =>
      'Schritt 2 von 3: Klicken Sie auf „Scan starten“ oder drücken Sie [Leertaste], um die gefilterten Projektionen bei rotierendem Projektionswinkel zu beobachten.';

  @override
  String get stage6Instruction3 =>
      'Schritt 3 von 3: Klicken Sie Sondenpunkte im Objektraum an. Die gefilterte Rückprojektion rekonstruiert die exakte Dämpfung: ≈ 1.0 innen und ≈ 0.0 außen.';

  @override
  String get stage6NarrowDescription =>
      'Die Hochpassfilterung der Projektionen mit Frank Natterers diskretem Rampenkern w_b(l) = b² / (π⁴(1 - 4l²)) schärft das Sinogramm. Gefilterte Rückprojektion rekonstruiert exakt: ≈ 1.0 im Phantom, ≈ 0.0 außerhalb.';

  @override
  String get stage6NarrowInstruction1 =>
      'Schritt 1 von 3: Das untere Diagramm zeigt die orange gefilterte Kurve mit negativen Nebenkeulen, die Unschärfe aufheben.';

  @override
  String get stage6NarrowInstruction2 =>
      'Schritt 2 von 3: Tippen Sie auf „Scan starten“, um die gefilterten Projektionen bei rotierendem Winkel zu beobachten.';

  @override
  String get stage6NarrowInstruction3 =>
      'Schritt 3 von 3: Tippen Sie Sondenpunkte im Objektraum an. Gefilterte Rückprojektion liefert ≈ 1.0 innen und ≈ 0.0 außen.';

  @override
  String get stage6NarrowSubtitle => 'Gefilterte Rückprojektion (FBP)';

  @override
  String get stage6NarrowTitle => 'Gefilterte Rekonstruktion';

  @override
  String get stage6Subtitle =>
      'Gefilterte Rückprojektion (FBP) mit Natterer-Rampenkern';

  @override
  String get stage6Title => 'Gefilterte Datenrekonstruktion';

  @override
  String get stage7Description =>
      'Im freien Spielmodus entwerfen Sie eigene Szenen mit mehreren Phantomscheiben. Fügen Sie Scheiben mit „+“ hinzu, ziehen Sie sie an die gewünschte Position und beobachten Sie, wie jede Scheibe ein additives Sinusband zum Sinogramm beiträgt. Nutzen Sie die gefilterte Rückprojektion, um Ihre Szenen zu rekonstruieren und die Innendichten zu prüfen.';

  @override
  String get stage7Instruction1 =>
      'Schritt 1 von 3: Tippen Sie oben rechts im Objektraum auf „+“, um weitere Phantomscheiben zu erstellen. Wählen und ziehen Sie Scheiben an beliebige Stellen im Kreis.';

  @override
  String get stage7Instruction2 =>
      'Schritt 2 von 3: Untersuchen Sie das Sinogramm. Jedes Phantom erzeugt eine eigene Sinusspur, und überlappende Bereiche addieren sich linear.';

  @override
  String get stage7Instruction3 =>
      'Schritt 3 von 3: Wechseln Sie im Objektraum in den Modus „Sonde“, um Punktrückprojektionen zu testen. Schalten Sie den Filter [F] um, um zu sehen, wie negative Nebenkeulen jedes einzelne Phantom rekonstruieren.';

  @override
  String get stage7NarrowDescription =>
      'Entwerfen Sie eigene Szenen mit mehreren Phantomscheiben. Fügen Sie mit „+“ Scheiben hinzu, verschieben Sie sie und erkunden Sie additive Sinogramme und gefilterte Rückprojektion.';

  @override
  String get stage7NarrowInstruction1 =>
      'Schritt 1 von 3: Tippen Sie im Objektraum auf „+“, um Phantomscheiben hinzuzufügen, und ziehen Sie sie in Position.';

  @override
  String get stage7NarrowInstruction2 =>
      'Schritt 2 von 3: Beobachten Sie im Sinogramm, wie sich mehrere Phantome im Radon-Raum linear addieren.';

  @override
  String get stage7NarrowInstruction3 =>
      'Schritt 3 von 3: Wechseln Sie zu „Sonde“ und schalten Sie Filter [F] um, um Ihre Phantome zu rekonstruieren.';

  @override
  String get stage7NarrowSubtitle => 'Multi-Phantom-Sandbox';

  @override
  String get stage7NarrowTitle => 'Freies Spiel';

  @override
  String get stage7Subtitle =>
      'Multi-Phantom-Szenen erstellen und Rekonstruktion erkunden';

  @override
  String get stage7Title => 'Freies Spiel & eigene Phantome';

  @override
  String stageIndicator(int stageNumber) {
    return 'Stufe $stageNumber von 7';
  }

  @override
  String stageTitle(int stageNumber, String title) {
    return 'Stufe $stageNumber: $title';
  }

  @override
  String get switchLanguageTooltip => 'Sprache wechseln';

  @override
  String get termsOfServiceButton => 'Nutzungsbedingungen';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeSection => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String unableToLoadDocument(String title) {
    return 'Dokument $title konnte nicht geladen werden.';
  }

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get websiteButton => 'www.gchouse.org';

  @override
  String get showAutoPlayTitle => 'Auto-Play-Schaltfläche anzeigen';

  @override
  String get showAutoPlaySubtitle =>
      'Auto-Play-Umschalter für automatische Präsentation anzeigen';

  @override
  String get autoPlayLabel => 'Auto-Play';

  @override
  String get autoPlayPauseLabel => 'Pause';

  @override
  String get autoPlayTooltip => 'Automatische Präsentation umschalten';

  @override
  String autoPlayStartingIn(int seconds) {
    return 'Auto-Play in $seconds s';
  }

  @override
  String get stage1AutoInstruction1 =>
      'Überblick über die Computertomographie und wie Röntgen-Linienintegrale innere Strukturen kodieren.';

  @override
  String get stage2AutoInstruction1 =>
      'Schritt 1 von 3: Die Auswahl eines Punktes (r, θ) im Sinogramm zeigt die zugehörige Gerade x·cos(θ) + y·sin(θ) = r und ihre Normale.';

  @override
  String get stage2AutoInstruction2 =>
      'Schritt 2 von 3: Das Durchlaufen des radialen Abstands r (-1 bis 1) verschiebt die Gerade im Objektraum.';

  @override
  String get stage2AutoInstruction3 =>
      'Schritt 3 von 3: Das Durchlaufen des Winkels θ (0 bis 2π) dreht die Gerade im Objektraum.';

  @override
  String get stage3AutoInstruction1 =>
      'Schritt 1 von 3: Das Bewegen des Prüfpunkts (x, y) im Objektraum zeichnet seine wechselnde Sinuskurve im Sinogramm.';

  @override
  String get stage3AutoInstruction2 =>
      'Schritt 2 von 3: Ein konstanter Winkel θ zeigt eine Schar paralleler Röntgenstrahlen über alle r.';

  @override
  String get stage3AutoInstruction3 =>
      'Schritt 3 von 3: Ein konstanter Abstand r zeigt Geraden tangential zu einem konzentrischen Kreis mit Radius |r|.';

  @override
  String get stage4AutoInstruction1 =>
      'Schritt 1 von 2: Das Verschieben der roten Phantomscheibe im Objektraum ändert die Position des inneren Objekts.';

  @override
  String get stage4AutoInstruction2 =>
      'Schritt 2 von 2: Beobachten Sie, wie sich Amplitude und Phase des 2D-Sinogrammschattens mit dem Phantom verschieben.';

  @override
  String get stage5AutoInstruction1 =>
      'Schritt 1 von 4: Das Bewegen des Prüfpunkts in die Phantomscheibe hinein und hinaus zeigt den Anstieg und Abfall des Rückprojektionsintegrals.';

  @override
  String get stage5AutoInstruction2 =>
      'Schritt 2 von 4: Das Durchlaufen eines einzelnen Röntgenstrahls im Sinogramm hebt die Absorption entlang dieses Strahls hervor.';

  @override
  String get stage5AutoInstruction3 =>
      'Schritt 3 von 4: Eine parallele Röntgenschar bei festem Winkel θ zeichnet das 1D-Projektionsprofil (cyanfarbene Kurve).';

  @override
  String get stage5AutoInstruction4 =>
      'Schritt 4 von 4: Das Schwenken der parallelen Röntgenschar über alle Winkel θ animiert das 1D-Projektionsprofil live.';

  @override
  String get stage6AutoInstruction1 =>
      'Schritt 1 von 3: Die orange Kurve zeigt die rampengefilterte Projektion mit scharfen negativen Nebenkeulen gegen Unschärfe.';

  @override
  String get stage6AutoInstruction2 =>
      'Schritt 2 von 3: Das Schwenken der gefilterten Projektionen über alle Winkel θ zeigt, wie die Kantenschärfung dem Phantom folgt.';

  @override
  String get stage6AutoInstruction3 =>
      'Schritt 3 von 3: Prüfpunkte innen und außen zeigen die gefilterte Rückprojektion mit ≈ 1,0 innen und ≈ 0,0 außen.';

  @override
  String get stage7AutoInstruction1 =>
      'Schritt 1 von 3: Das Hinzufügen mehrerer Phantomscheiben zeigt den Aufbau komplexer innerer Szenen.';

  @override
  String get stage7AutoInstruction2 =>
      'Schritt 2 von 3: Das Bewegen einer Phantomscheibe zeigt, wie sich die Sinusbänder im Sinogramm linear addieren.';

  @override
  String get stage7AutoInstruction3 =>
      'Schritt 3 von 3: Die gefilterte Rückprojektion rekonstruiert die innere Dichte jeder einzelnen Scheibe.';

  @override
  String get readAloudTitle => 'Text vorlesen';

  @override
  String get readAloudSubtitle =>
      'Sprachausgabe des Geräts für Stufen- und Schrittbeschreibungen verwenden';
}
