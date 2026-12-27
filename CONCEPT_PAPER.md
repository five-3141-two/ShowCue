# ShowCue -- Concept Paper

**Produktbeschreibung:** Professional Slideshow-Based Multimedia Player\
**Dokumenttyp:** Projektvorstellung und konzeptioneller Überblick\
**Stand:** 17. Dezember 2026

## 1. Was ist ShowCue?

ShowCue ist ein eigenständiger, professioneller Multimedia-Player für
Präsentationen und vergleichbare Abläufe, bei denen Videos gezielt
gesteuert und durch zeitbasierte Hinweise begleitet werden.

Im Mittelpunkt steht nicht das passive Abspielen eines Videos, sondern
die kontrollierte Durchführung einer Präsentation: Bestimmte Stellen
können die Wiedergabe anhalten, andere zeigen Sprechernotizen an,
während das Video weiterläuft.

ShowCue soll eine klare, reduzierte Oberfläche bieten und die
eigentliche Videodarstellung von der Bedienung trennen.

## 2. Das Bedienkonzept

ShowCue besteht im Kern aus zwei getrennten Fenstern:

-   **Video-Fenster:** zeigt das Videobild und einen minimalistischen
    Statusindikator. Videoausgabe und Rendering bleiben native
    Anwendungskomponenten.
-   **Controller-Fenster:** bietet Mediensteuerung, Marker-Navigation,
    Zeitinformationen und eine visuelle Timeline. Die Controller-UI wird
    mit HTML, CSS und TypeScript in einer nativen System-WebView
    dargestellt.

ShowCue bleibt eine native Desktop-Anwendung und ist keine reine
Web-Anwendung. Die Webtechnologie wird gezielt für die Controller-UI
eingesetzt.

Beide Fenster können unabhängig positioniert werden. Dadurch lässt sich
ShowCue sowohl mit mehreren Monitoren -- beispielsweise Video auf dem
Präsentationsbildschirm und Controller auf dem Arbeitsmonitor -- als
auch an einem einzelnen Monitor einsetzen.

Das Video-Fenster bleibt bewusst frei von einer dauerhaft sichtbaren
klassischen Bedienleiste.

## 3. Marker als zentrales Arbeitsmittel

Marker legen fest, an welchen Zeitpositionen besondere Aktionen
erfolgen.

ShowCue unterscheidet zwei grundlegende Markertypen:

-   **Pause-Marker:** Die Wiedergabe hält an der markierten Stelle an.
-   **Hinweis-Marker:** Eine Sprechernotiz wird angezeigt; die
    Wiedergabe läuft weiter.

Beide Markertypen können eine Notiz enthalten. Sprechernotizen werden
als Markdown gespeichert und in einer strukturierten Ansicht mit Titel,
Zeitmarke, Überschrift und formatierten Details dargestellt.

Die Notizanzeige orientiert sich immer an der aktuellen Position in der
Timeline. Bei normaler Wiedergabe wird der aktuelle Hinweis grün
gekennzeichnet. Nach manuellem Positionieren wird der letzte zur
Zielposition passende Hinweis orange markiert. Eine Vorschau zeigt den
nächsten Hinweis.

Damit bleibt sichtbar, welcher Hinweis zum aktuellen Ablauf gehört, auch
wenn in der Timeline vor- oder zurückgesprungen wurde.

## 4. Timeline und Navigation

Eine Thumbnail-Timeline soll den zeitlichen Verlauf des Videos sichtbar
machen. Sie zeigt die aktuelle Position und die gesetzten Marker. Die
Vorschaubilder werden in konfigurierbaren Zeitabständen erzeugt.

Zusätzlich ist ein Marker-Manager vorgesehen, mit dem Marker unabhängig
von der Wiedergabe angelegt, verschoben, gelöscht und später auch
importiert werden können.

Eine optionale Marker-Skip-Funktion soll es ermöglichen, eine
festgelegte Anzahl der nächsten Marker zu überspringen, ohne die
Markerstruktur zu verändern.

## 5. Anpassbarkeit durch Themes

Die Oberfläche soll weitgehend anpassbar sein: Symbole, Farben,
Beschriftungen, Größen, Sichtbarkeit und Anordnung der Bedienelemente
sowie Status- und Hinweisanzeigen.

Themes sollen extern bearbeitbar und ohne Neukompilierung austauschbar
sein. CSS gestaltet die WebView-basierte Controller-UI; Themes können
CSS-Variablen, definierte Komponentenstile und Assets verwenden. Die
Videoausgabe, der Core und die Wiedergabesteuerung bleiben nativ.

## 6. Plattformen und technische Grundlage

Die Entwicklung beginnt mit macOS 15 und neuer auf
Apple-Silicon-Systemen. Intel-Macs sind nicht vorgesehen. Linux ist die
nächste große Plattformstufe; Windows kann später evaluiert werden.

Der native Anwendungskern und die macOS-Integration werden zunächst in
Swift entwickelt. Die Controller-Oberfläche wird mit TypeScript, HTML
und CSS umgesetzt und auf macOS in WKWebView gehostet. Für die
Medienwiedergabe sind mpv/libmpv und FFmpeg vorgesehen. Die endgültige
Rendering-Lösung für macOS wird erst nach praktischen Prototyp- und
Kompatibilitätstests festgelegt.

Ein wesentliches Architekturziel ist die Trennung von Controller-UI,
Controller API, plattformunabhängiger Anwendungslogik,
Wiedergabe-Engine, Rendering und nativer Plattformintegration. Die
Controller API wird so gestaltet, dass die lokale WebView ein Client
ist und später prinzipiell auch externe Clients dieselbe Schnittstelle
verwenden könnten.

Die gleiche Controller-Oberfläche könnte zu einem späteren Zeitpunkt
auch in einem Browser auf einem iPad, Tablet oder Smartphone laufen.
ShowCue Core, Wiedergabe und Rendering würden dabei weiterhin auf dem
Mac ausgeführt; das externe Gerät wäre lediglich ein zusätzlicher
Controller-Client über das Netzwerk. Diese Fernsteuerung ist eine
offengehaltene Erweiterungsmöglichkeit und noch keine zugesagte Funktion
der ersten Version. Eine Umsetzung würde eine abgesicherte,
authentifizierte Netzwerk-API mit expliziter Freigabe erfordern. Auch die
lokale WebView-Kommunikation soll auf die benötigten Funktionen begrenzt
bleiben; Eingaben werden an der nativen Schnittstelle validiert.

Für spätere Plattformen werden native WebView-Hosts benötigt. Linux
bleibt die nächste mögliche Plattformstufe; die konkrete WebView- und
Systemintegration ist dort noch festzulegen. Windows kann später
evaluiert werden. ShowCue soll keine eigene Browser-Engine mitliefern.

## 7. Open Source

ShowCue wird unter **GNU GPL-3.0-or-later** veröffentlicht. Der
Quellcode soll öffentlich zugänglich sein. Forks, Verbesserungen und
Weiterentwicklungen sind ausdrücklich willkommen. Es werden keine
Lizenzgebühren für ShowCue erhoben.

Auch die eingebundenen Bibliotheken müssen Open Source und mit der
Projektlizenz vereinbar sein. Build-Konfigurationen, Quellstände und
Lizenzhinweise sollen nachvollziehbar dokumentiert werden.

## 8. Entwicklungsstand

ShowCue befindet sich in einer frühen Entwicklungsphase. Die
grundlegende Produktidee, Plattformstrategie, Lizenzierung und
wesentliche Marker-Regeln sind festgelegt.

Ein plattformunabhängiger Swift Core enthält bereits
Marker-Datenmodelle, JSON-Speicherung, Marker-Verwaltung und einen
ersten Playback-Monitor. Zum letzten bestätigten Stand waren 17
Core-Tests erfolgreich.

Die native Anwendungshülle, die WebView-Integration, die
TypeScript-Controller-UI, die Controller API, die eigentliche
mpv-Integration, das Rendering, die Timeline, der Marker-Editor und die
Theme-Integration sind noch nicht als fertig implementiert bestätigt. Die nächsten Schritte
konzentrieren sich auf den Abgleich und Ausbau des Core, die
Playback-Schnittstelle, die mpv-Anbindung und einen Rendering-Prototyp.

## 9. Projektprinzip

ShowCue soll ein verlässliches und anpassbares Präsentationswerkzeug
werden, dessen Bedienung einfach bleibt und dessen technische
Architektur langfristig erweiterbar ist.

**Play. Navigate. Control. Your Show.**

------------------------------------------------------------------------

*Dieses Concept Paper ist bewusst eine kompakte Einführung. Technische
Einzelheiten, verbindliche Detailregeln, offene Fragen und der
fortlaufend zu aktualisierende Implementierungsstand sind im separaten
Dokument „ShowCue -- Zentrales Projekthandbuch" festgehalten.*
