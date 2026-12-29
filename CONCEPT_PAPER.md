# ShowCue — Concept Paper

**Product description:** Professional Slideshow-Based Multimedia Player
**Document type:** Project introduction and conceptual overview
**Status:** 29 December 2026

## 1. What Is ShowCue?

ShowCue is an independent, professional multimedia player for presentations and similar workflows in which videos are deliberately controlled and accompanied by time-based cues.

The focus is not passive video playback but the controlled delivery of a presentation: defined positions can pause playback, while other markers display speaker notes without interrupting the video.

ShowCue will provide a clear, reduced interface and separate video presentation from control.

## 2. Control Concept

ShowCue consists primarily of two separate windows:

- **Video window:** shows the video and a minimalist status indicator. Video output and rendering remain native application components.
- **Controller window:** provides media control, marker navigation, time information, and a visual timeline. The Controller UI is implemented with HTML, CSS, and TypeScript inside Apple's WKWebView.

ShowCue remains a native desktop application, not a pure web application. Web technology is used specifically for the Controller UI. No custom or bundled browser engine is intended.

Both windows can be positioned independently, supporting multi-monitor use—for example video on a presentation display and controller on an operator monitor—as well as single-monitor use.

The video window intentionally has no permanently visible conventional control bar.

## 3. Markers as the Central Working Tool

Markers define time positions where special actions occur.

ShowCue distinguishes two fundamental marker types:

- **Pause marker:** pauses playback at the marked position.
- **Hint marker:** displays a speaker note while playback continues.

Both types may contain a note. Speaker notes are stored as Markdown and displayed in a structured view with title, timestamp, heading, and formatted details.

The note display follows the current timeline position. During normal playback the current hint is marked green. After manual positioning, the last hint matching the target position is marked orange. A preview shows the next hint. This keeps visible which hint belongs to the current flow even after moving forward or backward in the timeline.

The marker model is still under development. Valid newly created or modified marker data must respect a minimum position of `1,000 ms` and a minimum distance of `500 ms`; both limits apply in Core and can only be configured upward. New markers that are too close are corrected automatically where possible, existing markers are never silently moved, and impossible placements are rejected with a meaningful reason. Handling of legacy marker documents that violate the new rules remains open.

## 4. Timeline and Navigation

A thumbnail timeline will show the temporal progression of the video, including current position and markers. Thumbnails are generated at configurable intervals.

A marker manager is intended to create, move, delete, and later import markers independently of playback.

Navigation supports distinct modes:

- Direct marker navigation jumps to the next or previous markers—up to three in either direction—and pauses at the destination by default.
- Ordinary Fast Forward and Fast Backward use fixed speeds and ignore markers completely.
- Marker-aware Fast Navigation plays continuously through the media at 2x, 4x, or 8x until the next marker in the playback direction is reached, then pauses. Backward variants are intended subject to technical feasibility.

When several markers are crossed between position reports, the first marker encountered in playback direction is selected and playback is corrected to it before or as part of pausing. Later markers remain detectable after resuming. A new user command interrupts active marker navigation and invalidates pending actions from the previous operation. The authoritative keyboard table is maintained in [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md).

The former optional Marker-Skip idea remains a separate, open-scoped feature; its old keyboard defaults are superseded and no replacement shortcuts are assigned.

## 5. Customization Through Themes

The interface should be extensively customizable: symbols, colors, labels, sizes, visibility, arrangement of controls, and status and hint displays.

Themes should be externally editable and exchangeable without recompilation. CSS styles the WKWebView-based Controller UI; themes may use CSS variables, defined component styles, and assets. Video output, Core, and playback control remain native.

How themes apply consistently to native surfaces alongside the WKWebView Controller UI remains an open design decision.

## 6. Platforms and Technical Foundation

Development starts with macOS 15 and later on Apple Silicon systems. Intel Macs are not planned. Linux is the next major platform stage; Windows may be evaluated later.

The native application Core and macOS integration are developed in Swift. The Controller UI uses TypeScript, HTML, and CSS and is hosted in WKWebView on macOS.

mpv/libmpv together with FFmpeg is the established intended playback technology direction. The precise integration architecture and rendering solution will be determined through prototypes and compatibility tests. Continuous reverse playback is not assumed to be reliable; mpv documents significant limitations, and no ShowCue-specific feasibility test has been performed yet.

An essential architectural goal is the separation of Controller UI, Controller API, native Core and playback application logic, playback integration, rendering, and native platform integration. The Controller UI communicates through the Controller API and must not access internal Swift or mpv implementation details directly. The API is designed to preserve future transport flexibility; the local WKWebView is a client.

A separately named Playback Interface may be considered as a proposed architecture component, but its structure, location, and responsibilities are not yet approved.

The same Controller UI could later run in a browser on an iPad, tablet, or phone. ShowCue Core, playback, and rendering would continue on the Mac, with the external device as an additional Controller client. This remote control is a possible future extension, not a committed feature of the first version. Network transport, server architecture, authentication, pairing, encryption, and remote-access policy remain open decisions; none of these mechanisms is committed or prohibited in principle.

Future platforms will need native WebView hosts. Linux is the next possible platform stage; concrete WebView and system integration remain to be chosen. Windows may be evaluated later. ShowCue will not ship its own browser engine.

Localization is prepared from the beginning: English is the initial, reference, and fallback language; Controller UI text uses stable translation keys in per-language JSON catalogs; missing entries fall back to English; interpolation, pluralization, and separate locale formatting are supported. Core and Controller API use stable identifiers rather than display strings. See [Documentation/LOCALIZATION.md](Documentation/LOCALIZATION.md) for the proposal.

## 7. Open Source

ShowCue is released under **GNU GPL-3.0-or-later**. Source code is publicly available. Forks, improvements, and further development are explicitly welcome. No license fees are charged for ShowCue.

Bundled libraries must also be open source and compatible with the project license. Build configurations, source revisions, and license notices must be documented reproducibly.

## 8. Development Status

ShowCue is in an early development phase. The product idea, platform strategy, licensing, and binding marker constraints are established. Controller UI technology, localization architecture, playback modes, and navigation keyboard assignments are also established. Remaining technical and product-design choices are documented in the handbook.

A platform-independent Swift Core already contains marker data models, JSON storage, marker management, settings, and an initial forward-only playback monitor. At the last verified snapshot, 17 Core tests passed. The binding minimum-position/distance rules, directional crossing reliability, command interruption, and the full marker playback behavior are not yet implemented.

The native application shell, WKWebView integration, TypeScript Controller UI, Controller API, mpv integration, rendering, timeline, marker editor, localization implementation, and theme integration are not implemented. Next work focuses on documentation reconciliation, Core marker rules and crossing behavior, interruption design, playback architecture, the mpv reverse-playback feasibility spike, and subsequent application integration.

## 9. Project Principle

ShowCue should become a reliable and adaptable presentation tool whose operation remains simple and whose technical architecture remains extensible in the long term.

**Play. Navigate. Control. Your Show.**

---

*This Concept Paper is intentionally a compact introduction. Technical details, binding rules, open questions, and implementation status are maintained in [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md).*
