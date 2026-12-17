# ShowCue -- Zentrales Projekthandbuch

**Projekt:** ShowCue\
**Produktbeschreibung:** Professional Slideshow-Based Multimedia Player\
**Dokumenttyp:** Internes Projekthandbuch / verbindliche
Arbeitsgrundlage\
**Dokumentenstand:** 17. Dezember 2026\
**Status:** Arbeitsdokument; Implementierungsstände müssen anhand des
aktuellen Repositorys verifiziert werden.

------------------------------------------------------------------------

## 1. Zweck und Geltungsbereich

Dieses Handbuch ist die zentrale, ausführliche Arbeitsgrundlage für die
Konzeption und Entwicklung von ShowCue. Es bündelt Produktziele,
verbindliche Entscheidungen, technische Leitlinien, Daten- und
Bedienkonzepte, Implementierungsstand, offene Fragen und die empfohlene
Reihenfolge der nächsten Arbeiten.

Es richtet sich an Entwicklerinnen und Entwickler sowie an neue
ChatGPT-Arbeitskontexte, die die Entwicklung fortsetzen sollen.

**Rangfolge bei Widersprüchen:**

1.  Aktueller Quellcode und erfolgreich ausgeführte Tests beschreiben
    den tatsächlichen Implementierungsstand.
2.  Dieses Handbuch hält die zuletzt dokumentierten
    Projektentscheidungen und Anforderungen fest.
3.  Das separate Concept Paper ist eine bewusst verkürzte Einführung und
    ersetzt dieses Handbuch nicht.
4.  Ältere Chatverläufe und frühere Dokumentfassungen sind nur
    ergänzende Historie.

Bei Widersprüchen zwischen Code und Dokumentation darf nicht
stillschweigend angenommen werden, dass eine Seite korrekt ist.
Abweichung feststellen, mit dem Projektverantwortlichen klären und
danach Code bzw. Dokumentation angleichen.

## 2. Statuskennzeichnungen

Alle Aussagen sind nach ihrem Reifegrad zu unterscheiden:

-   **ENTSCHEIDUNG** -- verbindlich festgelegt.
-   **IMPLEMENTIERT** -- im Quellcode vorhanden; nicht automatisch als
    vollständig oder produktionsreif zu verstehen.
-   **GETESTET** -- durch einen konkret ausgeführten Test nachgewiesen.
    Testumfang und Datum nennen.
-   **GEPLANT** -- fachlich vorgesehen, aber noch nicht umgesetzt.
-   **VORLÄUFIG** -- bevorzugte Richtung, die noch praktisch validiert
    werden muss.
-   **OFFEN** -- noch keine Entscheidung getroffen.
-   **RISIKO** -- technische oder organisatorische Unsicherheit, die
    aktiv untersucht werden muss.

Eine Idee wird nicht dadurch zur Entscheidung, dass sie mehrfach
diskutiert wurde. Ebenso ist ein erfolgreicher Core-Test kein Nachweis
für eine noch nicht vorhandene App- oder mpv-Integration.

## 3. Projektidentität und Leitbild

### 3.1 Produktidee

ShowCue ist ein eigenständiger professioneller Multimedia-Player mit
Schwerpunkt auf slideshow-basierter Wiedergabe und präziser Steuerung
über zeitbasierte Marker.

Der Player ist für Präsentationen und vergleichbare Abläufe gedacht, bei
denen ein Video nicht nur abgespielt, sondern durch definierte
Haltepunkte und Sprechernotizen kontrolliert begleitet wird.

ShowCue soll nicht wie ein herkömmlicher Videoplayer mit ständig
sichtbarer Bedienleiste funktionieren. Die Videoausgabe und die
Bedienung werden bewusst getrennt.

### 3.2 Leitlinien

-   Eigenständige Anwendung, keine Abhängigkeit von IINA.
-   Zuverlässige Wiedergabe, insbesondere von MP4-Dateien.
-   Präzise und robuste Marker-Verarbeitung.
-   Klare Trennung von Videoausgabe und Controller.
-   Bedienbarkeit mit einem oder mehreren Monitoren.
-   Anpassbare Oberfläche und Statusanzeigen.
-   Plattformunabhängige Datenmodelle und Austauschformate.
-   Nachvollziehbare, reproduzierbare und lizenzkonforme Builds.
-   Open Source und ausdrücklich erwünschte Beiträge der Community.

### 3.3 Nicht-Ziele der ersten Phase

-   Linux und Windows müssen nicht bereits in der ersten macOS-Phase
    produktionsreif sein.
-   Keine Übernahme des IINA-Interfaces.
-   Keine unkritische Übernahme sämtlicher mpv-Funktionen und
    -Abhängigkeiten.
-   Kein vollständiger CSS-/Browser-Stack für die Oberfläche.
-   Noch keine endgültige Festlegung auf ein macOS-Rendering-Backend.
-   Noch keine endgültige Festlegung auf externe Marker-Importformate.

## 4. Plattform- und Entwicklungsstrategie

### 4.1 Plattform-Roadmap

  Plattform   Status / Ziel
  ----------- -----------------------------------
  macOS       Erste und primäre Implementierung
  Linux       Nächste große Plattformstufe
  Windows     Optionale spätere Evaluierung

**ENTSCHEIDUNG:** Zuerst macOS, danach Linux. Windows ist derzeit
optional.

### 4.2 macOS-Zielplattform

-   Mindestversion: **macOS 15**.
-   Zielarchitektur: **Apple Silicon / ARM64**.
-   Intel-Macs sind nicht vorgesehen.
-   Es gibt keine künstliche obere macOS-Versionsgrenze.
-   Neue macOS-Versionen müssen auf Kompatibilität getestet werden.

Entwicklungs- und Testumgebung zum dokumentierten Stand:

-   Primäres Entwicklungssystem: macOS 15.7.7.
-   Zusätzliches Testsystem: Mac mini M6 mit macOS 27.
-   Xcode 26.3, Swift 6.2.4, macOS SDK 26.2.
-   Core-Package Deployment Target: macOS 15.

Die konkrete lokale Umgebung ist bei jeder Übergabe anhand des Rechners
und des Repositorys zu prüfen. Versionsangaben in diesem Abschnitt sind
ein dokumentierter Snapshot, keine dauerhafte Vorgabe.

### 4.3 Kompatibilitätsgrundsatz

Ein neueres SDK darf verwendet werden, solange die Anwendung auf macOS
15 lauffähig bleibt. Neuere APIs müssen durch Availability-Prüfungen
abgesichert werden. macOS 15 ist die Mindestversions-Testbasis; macOS 27
dient als zusätzliche Zukunfts- und Integrationstestplattform.

## 5. Architekturgrundsätze

### 5.1 Schichtenmodell

Die Anwendungslogik soll möglichst unabhängig von Betriebssystem,
UI-Framework und Wiedergabe-Engine bleiben.

1.  **ShowCue Core**
    -   Marker, Marker-Sammlungen und Markerlogik
    -   Zeit- und Datenmodelle
    -   Einstellungen
    -   Theme-Modelle und Theme-Regeln
    -   Import und Export
2.  **ShowCue Playback Interface**
    -   Engine-neutrale Schnittstelle für Mediensteuerung und
        Wiedergabeereignisse
    -   Keine mpv-spezifischen Typen in der Core-Logik
3.  **mpv Adapter**
    -   Übersetzung zwischen Playback Interface und libmpv
    -   Verarbeitung asynchroner Kommandos, Eigenschaften und Ereignisse
4.  **Plattformintegration**
    -   macOS zunächst mit SwiftUI, AppKit und erforderlichen
        System-APIs
    -   später eigene native Integration für Linux und gegebenenfalls
        Windows
5.  **Rendering Backend**
    -   Von der Wiedergabesteuerung getrennt
    -   Austauschbar halten; endgültige macOS-Lösung ist offen

### 5.2 Technologiebasis

  Technologie             Rolle                     Status
  ----------------------- ------------------------- -------------------------------
  Swift                   Programmiersprache        Festgelegt
  SwiftUI / AppKit        Native macOS-Oberfläche   Vorgesehen
  Swift Package Manager   Core-Paket                Bereits verwendet
  mpv / libmpv            Wiedergabe-Engine         Vorgesehen, Integration offen
  FFmpeg                  Multimedia-Grundlage      Vorgesehen
  libplacebo              Möglicher GPU-Pfad        Zu prüfen

Die konkrete Bibliotheks- und Build-Konfiguration ist noch zu
spezifizieren und praktisch zu testen.

### 5.3 Rendering-Risiko

Die endgültige Einbettung von libmpv in eine native macOS-Oberfläche ist
nicht entschieden.

Bisherige Recherchehinweise: - Die libmpv Render API dokumentiert unter
anderem OpenGL. - Der macOS-OpenGL-Pfad ist mit CGL verbunden. - Apple
hat OpenGL als veraltet eingestuft und empfiehlt Metal für neue
Grafikentwicklung. - Ein natives Metal-Backend für die libmpv Render API
war in den bisher geprüften offiziellen Unterlagen nicht dokumentiert. -
`macvk` ist ein experimenteller Vulkan-Kontext für macOS und nicht
gleichbedeutend mit einer nativen Metal-Render-API. - Klassische
Fenstereinbettung und Vollbildverhalten müssen ebenfalls praktisch
geprüft werden.

**VORLÄUFIGE VORGABE:** Noch keinen Renderer endgültig festlegen. Einen
Prototyp auf macOS 15.7.7 bauen und auf macOS 27 gegenprüfen. Mindestens
Wiedergabe, Größenänderung, Vollbild, Monitorwechsel, Hardware-Decoding
und Stabilität testen.

Die Marker- und Anwendungslogik darf nicht von einer konkreten
Renderer-Entscheidung abhängig werden.

## 6. mpv, FFmpeg und Open-Source-Abhängigkeiten

### 6.1 Grundsatz

ShowCue verwendet ausschließlich Open-Source-Komponenten. Proprietäre
oder nicht weiterverteilbare Komponenten dürfen nicht Bestandteil der
Distribution werden.

Eine kompatible Grundversion von mpv und FFmpeg soll mit der Anwendung
ausgeliefert werden. Optional soll die Anwendung neuere Versionen
herunterladen und nach Prüfung verwenden können.

### 6.2 Build-Strategie

Die vollständige Homebrew-Abhängigkeitsstruktur von mpv ist umfangreich.
Deshalb soll nicht einfach der gesamte Homebrew-Build samt
Abhängigkeiten gebündelt werden.

Stattdessen: - mpv und FFmpeg aus festgelegten Quellständen bauen. - Nur
tatsächlich benötigte Funktionen aktivieren. - Optionale Abhängigkeiten
gezielt deaktivieren. - Quellrevisionen, Build-Optionen und lokale
Änderungen dokumentieren. - Reproduzierbare Build-Schritte
bereitstellen. - Lizenz- und Copyright-Hinweise mitliefern. - Keine
FFmpeg-Builds mit `--enable-nonfree` verwenden.

mpv 0.42.0 wurde in einer früheren Recherche als Referenz betrachtet.
Vor dem produktiven Pinning müssen Version, Quellrevision und
Kompatibilität erneut geprüft werden.

### 6.3 Vorläufige Funktionsauswahl

  Komponente/Funktion   Einschätzung
  --------------------- ------------------------------------
  mpv / libmpv          Erforderlich
  FFmpeg                Erforderlich
  libplacebo            Für GPU-Pfad einplanen und prüfen
  VideoToolbox          Hardware-Decoding auf macOS prüfen
  Lua / LuaJIT          Zunächst nicht vorgesehen
  JavaScript / MuJS     Zunächst nicht vorgesehen
  VapourSynth           Zunächst nicht vorgesehen
  yt-dlp                Zunächst nicht vorgesehen
  Blu-ray/DVD           Zunächst nicht vorgesehen
  libass / Untertitel   Offen
  Netzwerk-Wiedergabe   Offen

Die Liste ist vorläufig. Vor dem Deaktivieren von Funktionen sind
Auswirkungen auf benötigte Formate und Wiedergabepfade zu prüfen.

### 6.4 Lizenzierung

**ENTSCHEIDUNG:** ShowCue steht unter **GNU GPL-3.0-or-later**. Für
ShowCue selbst werden keine Lizenzgebühren erhoben. Forks, Änderungen
und Weiterverbreitung sind im Rahmen der GPL ausdrücklich erwünscht.

Abhängigkeiten müssen mit der Projektlizenz vereinbar sein. Die
tatsächlich verwendeten Quellbestandteile und transitiven Abhängigkeiten
sind einzeln zu prüfen.

Zu beachten: - mpv ist standardmäßig GPL-2.0-or-later; mit `-Dgpl=false`
kann eine reduzierte Zusammenstellung ohne GPL-exklusive Bestandteile
als LGPL-2.1-or-later gebaut werden. Die konkrete Build-Zusammenstellung
ist entscheidend. - FFmpeg ist standardmäßig LGPL-2.1-or-later;
aktivierte GPL-Komponenten ändern die Lizenzierung des Builds. -
`--enable-nonfree` ist ausgeschlossen. - Lizenz jeder transitiven
Abhängigkeit prüfen.

Für jede ausgelieferte Komponente dokumentieren: - Name und Version -
Quellrepository und exakte Revision - Lizenz - Build-Optionen - lokale
Änderungen - erforderliche Copyright- und Lizenztexte - bereitgestellte
Quellcodes und Build-Anleitungen

Die Datei `Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md` ist hierfür
maßgeblich und muss vor einer Distribution vervollständigt werden.

### 6.5 Updates

Updates von mpv/FFmpeg sind optional. Version und Kompatibilität müssen
vor Aktivierung geprüft werden. Eine vorherige funktionierende Version
soll möglichst für Rollback erhalten bleiben. Aktivierung vorzugsweise
sicher und nach Neustart.

## 7. Fenster- und Bedienkonzept

### 7.1 Video-Fenster

Das Video-Fenster zeigt: - das Videobild - einen minimalistischen
Wiedergabestatus

Es gibt keine dauerhaft sichtbare klassische Mediensteuerung im
Video-Fenster.

Statuskonzept: - Grün: Wiedergabe - Rot: Pause

Symbol, Farbe, Größe und Position sollen anpassbar sein. Eigene
SVG-Symbole sind vorgesehen, sofern sicher und zuverlässig umsetzbar.
Fenster- und Vollbildmodus sowie freie Positionierung und Größenänderung
sind erforderlich. Das Mausrad darf nicht versehentlich die
Wiedergabeposition verändern.

### 7.2 Controller-Fenster

Vorgesehene Steuerung: - Play, Pause, Stop - vorheriger und nächster
Marker - Vollbild- und Fenstermodus - aktuelle Wiedergabeposition und
Gesamtdauer - Thumbnail-Timeline und Marker-Anzeige

Bedienelemente sollen hinsichtlich Symbol, Beschriftung, Symbolfarbe,
Hintergrundfarbe, Größe, Sichtbarkeit und Reihenfolge/Position
konfigurierbar sein.

Das Controller-Fenster ist frei positionierbar und kann optional immer
im Vordergrund bleiben.

### 7.3 Mehrere Monitore

Bevorzugtes Szenario: Video auf Monitor 1, Controller auf Monitor 2.

Zusätzlich: - beide Fenster auf einem Monitor - Video im Vollbild,
Controller bleibt erreichbar - Positionen und Größen speichern und
wiederherstellen

Vollbild-, Spaces- und Multi-Monitor-Verhalten muss auf macOS praktisch
getestet werden.

## 8. Wiedergabe und Wiederaufnahme

Die letzte Wiedergabeposition soll pro Videodatei gespeichert werden
können.

Beim erneuten Öffnen abhängig von der Einstellung: - immer fragen -
immer am Anfang beginnen - immer an letzter Position fortsetzen

Bei Nachfrage werden die gespeicherte Position und die Optionen „Am
Anfang beginnen" bzw. „Fortsetzen" angezeigt. Das Speichern der Position
muss abschaltbar sein.

Weitere vorgesehene Einstellungen: - Datei beim Öffnen zunächst
pausieren. - Optional beim Öffnen direkt Vollbild verwenden. -
Bildschirmschoner während der Wiedergabe verhindern. - Standardmäßig
auch während Pause verhindern; optional normales macOS-Verhalten
zulassen.

Für macOS ist eine passende IOPMAssertion vorgesehen. Sie muss abhängig
von Wiedergabezustand und Einstellungen korrekt gehalten und freigegeben
werden.

## 9. Marker-System

### 9.1 Datenmodell und Speicherung

Marker werden pro Video in einer eigenen JSON-Datei gespeichert.

Im dokumentierten Implementierungsstand vorhanden: - `Marker` -
`MarkerVideoReference` - `MarkerDocument` - `MarkerDocumentStore` -
`MarkerCollection`

Ein Marker besitzt derzeit: - UUID - `timeMilliseconds` als maßgebliche
Zeitangabe - optionalen Namen - optionale Beschreibung - `timeText` als
abgeleitete Darstellung `hh:mm:ss,mmm`

`timeText` wird aus Millisekunden erzeugt und ist keine maßgebliche
Datenquelle. Stunden dürfen mehr als zwei Stellen haben. Negative
Markerzeiten werden abgewiesen.

Das Dokument verwendet die Kennung `ShowCueMarkers`, eine
Versionsnummer, eine Video-Referenz mit Dateiname/Pfad und eine
Marker-Liste. Unbekannte Formate und nicht unterstützte Versionen werden
abgewiesen.

Absolute Pfade sind für plattformübergreifende Identität ungeeignet; die
Videoidentifikation muss für portable Archive weiterentwickelt werden.

### 9.2 MarkerCollection

Im dokumentierten Stand implementiert: - chronologische Sortierung -
Hinzufügen und Entfernen per UUID - Navigation zum nächsten und
vorherigen Marker - Aktualisieren und Verschieben

Bei identischen Zeitpositionen wird deterministisch über UUID sortiert.
Automatisches Verschieben nachfolgender Marker im Editor ist noch nicht
implementiert.

### 9.3 MarkerPlaybackMonitor

Ein plattformunabhängiger `MarkerPlaybackMonitor` wurde implementiert.
Dokumentierte Phasen: - `monitoring` - `seekingToMarker` -
`pausingAtMarker` - `pausedAtMarker`

Der Monitor erkennt einen überschrittenen Marker und fordert zunächst
einen Seek an. Erst nach bestätigtem Seek-Abschluss wird Pause
angefordert. Nach bestätigter Pause befindet er sich in
`pausedAtMarker`.

Diese Trennung ist erforderlich, weil mpv asynchron arbeitet. Eine Pause
darf nicht als abgeschlossen gelten, bevor der Seek bestätigt wurde.

### 9.4 Verbindliche Marker-Regeln

  -----------------------------------------------------------------------
  Situation                           Verhalten
  ----------------------------------- -----------------------------------
  Normale Wiedergabe                  Jeder Marker wird erkannt; am
                                      Marker positionieren und pausieren

  Verzögerte Positionsmeldungen       Übersprungene Marker nicht
                                      verlieren; ersten überquerten
                                      Marker zuerst behandeln

  Mehrere Marker in einem             Am ersten Marker anhalten; nach
  Positionssprung                     Fortsetzung den nächsten erkennen

  Manuelles Positionieren in Timeline Marker auf übersprungenem Weg
                                      ignorieren; Überwachung ab neuer
                                      Position fortsetzen

  Schnelles Vorwärtsspulen            Standardmäßig Marker ignorieren

  Schnelles Rückwärtsspulen           Standardmäßig Marker ignorieren

  Rückkehr zur normalen               Normale Markerüberwachung
  Geschwindigkeit                     reaktivieren
  -----------------------------------------------------------------------

Zwei getrennte Einstellungen: - „Marker beim schnellen Vorwärtsspulen
berücksichtigen" - „Marker beim schnellen Rückwärtsspulen
berücksichtigen"

Beide standardmäßig deaktiviert. Rückwärtsreihenfolge und Verhalten bei
aktivierter Option sind gesondert zu prüfen.

### 9.5 Asynchronität und Robustheit

Der Core-Monitor ist noch keine vollständige mpv-Integration. Zu
implementieren bzw. zu prüfen: - Timeouts und Fehler bei ausbleibenden
Seek-/Pause-Bestätigungen - eindeutige Zuordnung von mpv-Ereignissen zu
angeforderten Aktionen - Unterscheidung zwischen manuellem Seek,
Geschwindigkeitsänderung und normaler Wiedergabe - Dateiende, Abbruch
und Medienwechsel - konsistente Wiederherstellung nach Fehlern

Eine beliebige Millisekundenposition garantiert nicht zwingend einen
exakt darstellbaren Videoframe. Datenmodell und angeforderter
Seek-Zeitpunkt bleiben präzise; die Darstellung hängt von Framegrenzen
und Decoder-/Seek-Verhalten ab.

### 9.6 Markertypen und Sprechernotizen

**GEPLANT / fachlich festgelegt:** Es gibt zwei Markertypen: -
**Pause-Marker:** hält die Wiedergabe am Marker an. -
**Hinweis-Marker:** zeigt eine Sprechernotiz, ohne die Wiedergabe
anzuhalten.

Beide Typen dürfen eine Notiz besitzen. Ein Pause-Marker ohne Notiz
ändert den aktuell angezeigten Hinweis nicht.

Notizen werden als Markdown gespeichert. Die Anzeige erfolgt
standardmäßig im Controller; optional kann dieselbe Ansicht in einem
separaten dritten Fenster erscheinen. Beide Ansichten spiegeln denselben
Timeline-Zustand.

Notizansicht: - Aktueller Hinweis: Titel, Zeitmarke, Überschrift und aus
Markdown gerenderte Details. - Nächster Hinweis: Titel, Zeitmarke und
Überschrift; visuell vom aktuellen Hinweis getrennt.

Positionslogik: - Bei jeder Positionsänderung wird der aktuelle Hinweis
anhand der neuen Timeline-Position neu bestimmt. - Aktuell ist der
zeitlich letzte Marker an oder vor der Position, der eine Notiz enthält
-- unabhängig vom Markertyp. - Der nächste Hinweis ist der nächste
Marker nach der Position, der eine Notiz enthält. - Marker ohne Notiz
werden bei der Notizermittlung übersprungen. - Regulärer
Wiedergabefortschritt: grüner Punkt. - Manuelle Timeline-Positionierung:
orange Kennzeichnung des letzten gültigen Hinweises. Damit wird
kenntlich, dass dessen Marker bereits überschritten sein kann. - Ein
manueller Sprung über mehrere Hinweise zeigt den letzten Hinweis vor der
Zielposition. - Ein Sprung vor den ersten Notiz-Marker zeigt keinen
aktuellen Hinweis. - Anzeige bleibt stets an die Timeline-Position
gebunden und wird nicht unabhängig festgehalten.

Die Wiedergabeintegration muss normalen Fortschritt und manuelles
Positionieren unterscheiden. Die Notizermittlung ist positionsbasiert
und darf nicht davon abhängen, ob beim Seek Marker-Ereignisse ausgelöst
werden.

Datenmodell/Migration: - Markermodell um Typ und optionale Notizfelder
erweitern. - Exakte Feldstruktur ist offen. - Bestehende Markerdateien
müssen versioniert migriert werden. - Alte Marker sollen standardmäßig
als Pause-Marker interpretiert werden, um bisheriges Verhalten zu
erhalten. - Standardformatierungen, Farben, Symbole und Größen sind
offen und sollen später vollständig über Themes konfigurierbar sein.

Offene Detailfrage: Mehrere Notiz-Marker mit identischer Zeitposition
benötigen eine explizite Tie-Break-Regel. Die bisherige UUID-Sortierung
ist deterministisch, aber ihre fachliche Bedeutung für die Notizanzeige
ist noch nicht festgelegt.

## 10. Marker-Verwaltung / Editor

Ein eigenständiger Marker-Manager ist vorgesehen, der Markerdateien auch
unabhängig vom Player bearbeiten kann.

Geplante Funktionen: - Marker importieren - Marker anzeigen und
auswählen - Marker zeitlich verschieben - nachfolgende Marker optional
um dieselbe Zeitdifferenz verschieben - Marker hinzufügen und löschen -
Änderungen speichern - möglichst Undo/Redo

Externe Importformate sind offen.

## 11. Thumbnail-Timeline

Geplant ist eine Timeline mit zeitlich korrekt positionierten
Vorschaubildern: - aktuelle Position als vertikale Linie - automatisches
Scrollen, damit die aktuelle Position sichtbar bleibt - Marker auf der
Timeline anzeigen - in der ersten Ausbaustufe keine Bedienung durch
Anklicken - konfigurierbares Thumbnail-Intervall, auch in
Zehntelsekunden (z. B. 0,1 / 0,5 / 1 / 2,5 / 5 / 10 Sekunden)

Offen: - Thumbnail-Erzeugung - Cache-Strategie und Speicherlimit -
Cache-Bereinigung - Verhalten bei sehr langen Videos und hoher
Thumbnail-Dichte

## 12. Themes und CSS-Theme-Format

### 12.1 Grundkonzept

Themes werden als JSON-Metadaten mit zugehörigen Assets verwaltet. Sie
sollen ohne Neukompilierung bearbeitet und ausgetauscht werden können.

Anpassbar: - Mediensteuerungs-Icons und Beschriftungen - Symbol- und
Hintergrundfarben - Größen, Sichtbarkeit, Reihenfolge und Position -
Wiedergabestatus im Video-Fenster - Notizansicht und ihre
Symbole/Farben - optional eigene SVG-Assets, sofern sicher und
zuverlässig unterstützt

Feather Icons wurden als möglicher Ausgangspunkt genannt; keine
endgültige Entscheidung.

### 12.2 CSS ist Designbeschreibung, nicht UI-Technologie

**ENTSCHEIDUNG:** CSS dient ausschließlich als externes Format zur
Beschreibung von Gestaltungseigenschaften. Es gibt keine
HTML-Oberfläche, keinen WebView und keinen Browser-Rendering-Stack. Die
Anwendung bleibt nativ (macOS: SwiftUI/AppKit; spätere Plattformen:
jeweilige native UI).

Eine eigene schlanke Theme-Engine interpretiert eine dokumentierte,
begrenzte CSS-Teilmenge und übergibt Werte über eine
plattformunabhängige Theme-Schnittstelle an native Komponenten.

Vorgesehene Teilmenge: - CSS Custom Properties - Farben -
Schriftfamilien und Schriftgrößen - Abstände und Innenabstände - Rahmen
und Eckenradien - Größen und Sichtbarkeit - definierte Komponenten- und
Zustandsregeln - einfache, klar begrenzte Selektoren

Kein vollständiger CSS-Browser und keine vollständige CSS-Layout- oder
Selektorimplementierung. Ungültige oder nicht unterstützte Eigenschaften
sollen erkannt und nachvollziehbar gemeldet werden.

Die konkrete Aufteilung zwischen `theme.json`, CSS-Dateien und Assets
sowie die Grammatik, Selektoren und Fehlerbehandlung sind offen.
Standarddesign und Defaultwerte werden später festgelegt.

## 13. Marker-Skip-Funktion

**GEPLANT, ausdrücklich noch nicht implementieren.**

-   Frei belegbare Tasten zum Überspringen der nächsten X erreichten
    Marker.
-   Standardbelegung: `1` bis `5`.
-   Tastendruck startet Wiedergabe und aktiviert Skip für X Marker.
-   Es werden Marker gezählt, keine Sekunden.
-   Nach X übersprungenen Markern pausiert der nächste Marker wieder
    normal.

Beispiel: Taste `3` überspringt die nächsten drei Marker; der vierte
Marker pausiert.

Statusanzeige im Video-Fenster: - vor dem ersten erreichten Marker: N
volle orange Punkte - beim ersten erreichten Marker: Ring für den
erreichten Marker plus verbleibende Punkte - Beispiel: `● ● ●` → `◉ ● ●`
→ `◉ ●` → `◉` - nach Abschluss wieder normaler grüner Wiedergabestatus

Symbol, Form, Farbe, Größe und Position konfigurierbar. Die Funktion
muss an tatsächliche Marker-Ereignisse gekoppelt sein, nicht an
Zeitintervalle oder bloße Positionsdifferenzen.

## 14. Plattformübergreifender Import und Export

Ein versioniertes, plattformunabhängiges ShowCue-Archiv im ZIP-Format
ist vorgesehen.

Möglicher Inhalt: - Manifest - Marker - portable Einstellungen - Themes
und Theme-Assets - Metadaten

Anforderungen: - keine plattformabhängigen absoluten Pfade als portable
Identität - OS-spezifische Fensterpositionen und Integrationsdaten
getrennt speichern - beim Import solche Daten ignorieren oder durch
Standardwerte ersetzen - Importvorschau mit Ergänzungen und
Überschreibungen - versionierte Datenformate und Migrationen -
Konfliktbehandlung und Sicherung bestehender Daten

## 15. Dokumentierter Implementierungsstand

**Wichtig:** Dieser Abschnitt ist ein Snapshot aus dem bisherigen
Entwicklungsverlauf und muss vor jeder neuen Implementierungsarbeit mit
dem tatsächlichen Repository abgeglichen werden.

### 15.1 Repository

Projektpfad: `~/Developer/ShowCue`\
Hauptbranch: `main`

Dokumentierte Struktur:

``` text
ShowCue/
├── .gitignore
├── LICENSE
├── README.md
├── Documentation/
│   ├── ARCHITECTURE.md
│   ├── DATA_FORMAT_MARKERS.md
│   └── OPEN_SOURCE_AND_DEPENDENCIES.md
├── Core/
│   ├── Package.swift
│   ├── Sources/ShowCueCore/
│   │   └── Markers/
│   │       ├── Marker.swift
│   │       ├── MarkerDocument.swift
│   │       ├── MarkerDocumentStore.swift
│   │       ├── MarkerCollection.swift
│   │       └── MarkerPlaybackMonitor.swift
│   └── Tests/ShowCueCoreTests/
└── ShowCue.xcworkspace
```

Diese Struktur ist vereinfacht und muss bei Übergabe überprüft werden.

### 15.2 Core-Bausteine

Zum letzten dokumentierten Stand vorhanden: - Marker-Datenmodell -
JSON-Dokumentformat und Validierung - JSON-Speichern und Laden -
`MarkerCollection` - `MarkerPlaybackMonitor` - `MarkerPlaybackSettings`
mit getrennten Einstellungen für schnelles Vorwärts- und Rückwärtsspulen

`Core/Package.swift` verwendet `.macOS(.v15)`.

### 15.3 Tests

Zum letzten bestätigten Stand waren **17 Core-Tests erfolgreich**.
Abgedeckt waren unter anderem: - Zeitformatierung - JSON-Roundtrip und
Regenerierung von `timeText` - ungültige Formatkennung und Version -
Speichern und Laden - Marker-Sortierung und Verwaltung - Erkennung von
Markerüberschreitungen - Seek-Bestätigung vor Pause - Marker-Pause und
Fortsetzung

Vor jeder Weiterentwicklung `swift test` erneut ausführen. Neue
Funktionen benötigen passende Tests. Die Zahl 17 ist kein aktueller
Testnachweis, wenn seitdem Code geändert wurde.

### 15.4 Noch nicht als implementiert bestätigt

Zum dokumentierten Stand waren insbesondere noch nicht fertig: - native
macOS-Anwendung und Video-Fenster - Controller-Fenster - ShowCue
Playback Interface - mpv Adapter und libmpv-Integration -
Rendering-Prototyp - Hardware-Decoding-Integration - Timeline und
Thumbnail-Erzeugung - Marker-Editor - Theme-Engine und CSS-Parser -
Import-/Export-Archiv - Wiedergabepositionsspeicherung -
Bildschirmschoner-Integration - Marker-Skip-Funktion - Markertypen und
versionierte Migration - positionsbasierte Sprechernotiz-Ermittlung -
Notizansicht im Controller und optionalem separatem Fenster

## 16. Entwicklungsumgebung und Arbeitsweise

### 16.1 Umgebung (dokumentierter Snapshot)

-   Entwicklungsbenutzer: `spr`
-   Projekt: `/Users/spr/Developer/ShowCue`
-   Xcode: `/Applications/Xcode.app`
-   Xcode 26.3
-   Swift 6.2.4
-   macOS SDK 26.2
-   Git 2.50.1
-   Apple Silicon

Ein normaler Entwicklungsbenutzer `spr` und ein separater Admin-Benutzer
`admin.user` sind vorgesehen. `spr` ist absichtlich nicht in sudoers
eingetragen. Diese Trennung soll beibehalten werden; administrative
Arbeiten erfolgen über den Admin-Account.

### 16.2 Bevorzugter Workflow

-   Terminal für Verzeichnisstruktur, Dokumentation, Git,
    Swift-Package-Builds und Tests.
-   Xcode für Swift-Code, Navigation und Debugging.
-   Änderungen in kleinen, nachvollziehbaren Schritten.
-   Nach jedem abgeschlossenen Schritt Build und Tests ausführen.
-   Erst nach erfolgreicher Prüfung committen.
-   Keine unklaren Änderungen an Abhängigkeiten oder
    Build-Konfigurationen.
-   Nicht behaupten, etwas sei gebaut/getestet, ohne den entsprechenden
    Befehl tatsächlich ausgeführt und dessen Ergebnis geprüft zu haben.

Core-Kommandos:

``` bash
cd ~/Developer/ShowCue/Core
swift build
swift test
```

Git-Status:

``` bash
cd ~/Developer/ShowCue
git status
```

### 16.3 Git- und Commit-Historie (bekannter Ausschnitt)

-   Git-Repository initialisiert, Branch `main`.
-   Commit `100e315`: `Implement marker data model and JSON storage`.
-   Commit `2cdea0c`: `Add GNU GPL-3.0-or-later license`.
-   Weitere Commits für README und Marker-Playback-Funktionen wurden im
    Verlauf erwähnt; ihre Hashes sind hier nicht vollständig
    dokumentiert.
-   Ein sauberer Working Tree wurde nach einem früheren Commit gemeldet;
    daraus darf kein aktueller sauberer Status abgeleitet werden.

Vor Änderungen immer `git status`, `git log -5 --oneline` und die
tatsächliche Dateistruktur prüfen.

## 17. Nächste empfohlene Arbeitsschritte

Die folgende Reihenfolge ist eine Empfehlung, keine bereits erfolgte
Umsetzung.

### Priorität 1 -- Repository- und Dokumentationsabgleich

-   aktuellen Git-Status, letzte Commits und Dateien prüfen
-   `Documentation/ARCHITECTURE.md`, `DATA_FORMAT_MARKERS.md` und
    `OPEN_SOURCE_AND_DEPENDENCIES.md` gegen dieses Handbuch abgleichen
-   dokumentierten Core-Stand durch Build und Tests bestätigen

### Priorität 2 -- Markermodell und Sprechernotizen spezifizieren

-   Datenfelder für Markertyp und Notiz festlegen
-   Migration von Marker-Dokumentversion 1 auf neue Version
    spezifizieren
-   alte Marker als Pause-Marker migrieren
-   Gleichzeitigkeit mehrerer Notizmarker fachlich definieren
-   Positionsabfrage für aktuellen und nächsten Hinweis spezifizieren
-   Tests für manuelle Sprünge, normalen Fortschritt und Marker ohne
    Notiz ergänzen

### Priorität 3 -- Playback Interface

Engine-neutrale Schnittstelle entwerfen für: - Medium öffnen und
schließen - Play / Pause / Stop - Seek - Position und Dauer -
Wiedergabegeschwindigkeit und Status - Fehlerzustände - asynchrone
Ereignisse und Bestätigungen

Keine mpv-spezifischen Typen in den plattformunabhängigen Core
durchreichen.

### Priorität 4 -- mpv Adapter und Fehlerrobustheit

-   libmpv initialisieren und konfigurieren
-   Medien öffnen und schließen
-   Kommandos ausführen
-   Eigenschaften und Ereignisse asynchron auslesen
-   Seek-/Pause-Bestätigungen eindeutig zuordnen
-   Timeout, Fehler, Abbruch und Medienwechsel behandeln
-   MarkerPlaybackMonitor anbinden

### Priorität 5 -- Rendering-Prototyp

-   Optionen auf macOS 15.7.7 testen
-   auf macOS 27 gegenprüfen
-   Vollbild, Größenänderung, Monitorwechsel und Hardware-Decoding
    testen
-   erst anhand der Ergebnisse initiales Backend wählen

### Priorität 6 -- Native Oberfläche

-   Video-Fenster und Statusindikator
-   Controller-Fenster
-   grundlegende Mediensteuerung
-   Fenster- und Monitorverwaltung

### Priorität 7 -- Timeline und Markerwerkzeuge

-   Markerdateien pro Video laden und speichern
-   Markerüberwachung mit bestätigten Wiedergabeereignissen verbinden
-   Timeline und Markeranzeige
-   Thumbnail-Erzeugung und Cache-Konzept
-   Marker-Editor

Die genaue Priorisierung kann sich nach dem Repository-Abgleich ändern.

## 18. Offene Entscheidungen und Risiken

1.  Endgültiges macOS-Rendering-Backend für libmpv.
2.  Exakte mpv-, FFmpeg- und libplacebo-Versionen sowie Build-Optionen.
3.  Vollständige Lizenzprüfung transitiver Abhängigkeiten.
4.  Untertitel-Unterstützung und libass.
5.  Netzwerk-Wiedergabe.
6.  Plattformübergreifende Videoidentifikation.
7.  Externe Marker-Importformate.
8.  Thumbnail-Cache und Speicherverwaltung.
9.  SVG-Rendering und Sicherheits-/Kompatibilitätsgrenzen.
10. Vollbild- und Spaces-Verhalten mit separatem Controller.
11. Fehler- und Timeout-Strategie für asynchrone mpv-Ereignisse.
12. Linux-Technologie für UI und Systemintegration.
13. Exakte CSS-Teilmenge, Selektorregeln und Fehlerbehandlung.
14. Exakte Feldstruktur und Migration für Hinweis-Marker und Notizen.
15. Tie-Break-Regel für mehrere Notizmarker mit identischer
    Zeitposition.
16. Portable Videoidentität und Konfliktverhalten beim Import.

## 19. Regeln für die Zusammenarbeit mit einem neuen Chat

Zu Beginn einer neuen Arbeitssitzung: 1. Dieses Handbuch und das Concept
Paper als Projektquellen lesen. 2. Aktuellen Repository-Stand prüfen,
wenn Codearbeit ansteht. 3. Zwischen Entscheidung, Implementierung, Test
und Planung unterscheiden. 4. Keine bereits bekannten
Projektentscheidungen erneut abfragen, sofern sie dokumentiert sind. 5.
Bei fehlenden Informationen eine gezielte Frage stellen statt eine
Annahme als Fakt auszugeben. 6. Änderungen klein und schrittweise
umsetzen. 7. Nach jeder Implementierung Build und Tests ausführen. 8.
Nach fachlichen oder technischen Änderungen dieses Handbuch und
gegebenenfalls das Concept Paper aktualisieren. 9. Bei jeder Übergabe
den aktuellen Stand, offene Punkte und den nächsten konkreten Schritt
ergänzen.

Ein neuer Chat kann auf Basis dieses Dokuments die konzeptionelle Arbeit
fortsetzen. Für lückenlose Codearbeit ist zusätzlich das aktuelle
Repository erforderlich; ein Dokument allein beweist weder den
gegenwärtigen Dateistand noch den aktuellen Git-Status.

## 20. Kurzüberblick

ShowCue ist ein nativer, professioneller Slideshow-basierter
Multimedia-Player. Videoausgabe und Controller sind getrennt.
Zeitbasierte Marker steuern Pausen; Hinweis-Marker und
Markdown-Sprechernotizen unterstützen die Präsentation. Themes sollen
native Oberflächen über eine eigene Engine gestalten; CSS dient dabei
nur als eingeschränktes Designformat, nicht als HTML-UI.

Die erste Plattform ist macOS 15+ auf Apple Silicon. Linux folgt als
nächste große Plattformstufe. Swift bildet die Grundlage; mpv/libmpv und
FFmpeg sind als Wiedergabetechnologien vorgesehen. Renderer und konkrete
Build-Konfiguration sind noch zu validieren.

Der Core enthält bereits Marker-Modelle, JSON-Speicherung,
Marker-Verwaltung und einen Playback-Monitor. Der nächste größere
Entwicklungsschritt führt vom Core zu einer engine-neutralen
Playback-Schnittstelle, danach zu mpv-Integration und einem praktisch
validierten Rendering-Prototyp.

**Zentraler Architekturgrundsatz:** ShowCue darf nicht untrennbar an
mpv, ein bestimmtes Rendering-Backend oder eine einzelne Plattform
gekoppelt werden. Core, Wiedergabe-Engine, Rendering und native
Plattformoberfläche bleiben klar getrennt.
