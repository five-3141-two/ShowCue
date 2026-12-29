# ShowCue — Central Project Handbook

**Project:** ShowCue
**Product description:** Professional Slideshow-Based Multimedia Player
**Document type:** Internal project handbook / binding working basis
**Document status:** 29 December 2026
**Status:** Working document. Implementation status must be verified against the current repository.

---

## 1. Purpose and Scope

This handbook is the central, detailed working basis for ShowCue's conception and development. It combines product goals, binding decisions, technical guidelines, data and interaction concepts, implementation status, open questions, and the recommended order of future work.

It is intended for developers and new work sessions continuing the project.

**Order of precedence when sources conflict:**

1. Current source code and successfully executed tests describe the actual implementation status.
2. This handbook records the latest documented project decisions and requirements.
3. [CONCEPT_PAPER.md](CONCEPT_PAPER.md) is deliberately a concise introduction and does not replace this handbook.
4. Older chat histories and earlier document versions are supporting history only.

If code and documentation conflict, do not silently assume one side is correct. Record the discrepancy, clarify it with the project owner, and align code and documentation afterward.

### Related documents

- [CONCEPT_PAPER.md](CONCEPT_PAPER.md) — product introduction and overview.
- [Documentation/ARCHITECTURE.md](Documentation/ARCHITECTURE.md) — target architecture and boundaries.
- [Documentation/CONTROLLER_API.md](Documentation/CONTROLLER_API.md) — conceptual Controller API proposal.
- [Documentation/LOCALIZATION.md](Documentation/LOCALIZATION.md) — localization architecture.
- [Documentation/MPV_BACKWARD_FEASIBILITY.md](Documentation/MPV_BACKWARD_FEASIBILITY.md) — upstream reverse-playback evidence and spike scope.
- [Documentation/DATA_FORMAT_MARKERS.md](Documentation/DATA_FORMAT_MARKERS.md) — marker document format.
- [Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md](Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md) — licensing and dependency policy.

## 2. Status Labels

All statements are distinguished by maturity:

- **Binding Decision** — approved and mandatory.
- **Current Implementation** — present in source code; not automatically complete or production-ready.
- **Tested** — demonstrated by a specific executed test. Name scope and date.
- **Technical Proposal** — suggested design approach that is not approved.
- **Technical Feasibility Finding** — evidence about technical capability, distinct from product intent.
- **Open Decision** — no decision made yet.
- **Risk** — technical or organizational uncertainty that must be investigated.

Repeated discussion does not turn an idea into a decision. A successful Core test does not demonstrate a missing application or mpv integration.

## 3. Project Identity and Guiding Principles

### 3.1 Product Idea

ShowCue is an independent professional multimedia player focused on slideshow-based playback and precise control through time-based markers.

It serves presentations and comparable workflows in which a video is not merely played, but guided through defined pause points and speaker notes.

ShowCue does not behave like a conventional video player with a permanently visible control bar. Video output and control are deliberately separated.

### 3.2 Guiding Principles

- Independent application, not a dependency on IINA.
- Reliable playback, especially of MP4 files.
- Precise and robust marker processing.
- Clear separation between video output and controller.
- Usable with one or multiple monitors.
- Customizable interface and status displays.
- Platform-independent data models and exchange formats.
- Traceable, reproducible, license-compliant builds.
- Open source with community contributions explicitly welcome.

### 3.3 Non-Goals of the First Phase

- Linux and Windows do not need to be production-ready during the first macOS phase.
- Do not adopt the IINA interface.
- Do not uncritically adopt all mpv features and dependencies.
- Do not build a custom or bundled browser engine. The Controller UI intentionally uses Apple's system WKWebView.
- No final macOS rendering backend has been chosen yet.
- No final external marker import formats have been chosen yet.

## 4. Platform and Development Strategy

### 4.1 Platform Roadmap

| Platform | Status or goal |
|---|---|
| macOS | First and primary implementation |
| Linux | Next major platform stage |
| Windows | Optional later evaluation |

**Binding Decision:** macOS first, then Linux. Windows is currently optional.

### 4.2 macOS Target Platform

- Minimum version: **macOS 15**.
- Target architecture: **Apple Silicon / ARM64**.
- Intel Macs are not planned.
- There is no artificial upper macOS version limit.
- New macOS versions must be tested for compatibility.

Documented development and test environment snapshot:

- Primary development system: macOS 15.7.7.
- Additional test system: Mac mini M6 with macOS 27.
- Xcode 26.3, Swift 6.2.4, macOS SDK 26.2.
- Core package deployment target: macOS 15.

Verify the local environment at each handoff using the actual machine and repository. These versions are a documented snapshot, not a permanent requirement.

### 4.3 Compatibility Principle

A newer SDK may be used provided the application runs on macOS 15. Newer APIs require availability checks. macOS 15 is the minimum test baseline; macOS 27 is an additional future and integration test platform.

## 5. Architectural Principles

### 5.1 Layer Model

Application logic must remain as independent as possible from operating system, UI framework, and playback engine.

1. **ShowCue Core**
   - Markers, marker collections, and marker rules.
   - Time and data models.
   - Settings.
   - Theme models and theme rules.
   - Import and export.
   - Native Core owns playback-related application logic.
2. **Controller API** — **Binding Decision**
   - Clearly defined boundary through which the Controller UI communicates.
   - Independent of internal Swift and mpv implementation details.
   - Designed with future transport flexibility in mind.
   - Local WKWebView Controller UI is a client.
   - API versioning, schemas, event model, synchronization, correlation, error structure, transport, cancellation protocol, and remote-access mechanisms are **Technical Proposals** or **Open Decisions**.
3. **Controller UI** — **Binding Decision**
   - HTML, CSS, and TypeScript hosted in Apple's WKWebView on macOS.
   - Must not access Core or mpv internals directly.
4. **Playback integration and adapter** — **Technical Proposal / Open Decision**
   - The precise integration architecture, module boundaries, and adapter placement are not approved.
   - The playback technology direction is mpv/libmpv together with FFmpeg.
   - A separately named **Playback Interface** may be described as a proposed target-architecture component. Its type design, module boundaries, packaging, location, and responsibilities are **Open Decisions**, not binding architecture.
   - Regardless of interface structure, internal playback implementation must remain separated from Controller UI and Controller API.
5. **Platform integration**
   - macOS initially with SwiftUI, AppKit, WKWebView hosting, and required system APIs.
   - Later native integration for Linux and possibly Windows.
6. **Rendering backend**
   - Separate from playback control.
   - Keep replaceable; final macOS solution remains **Open Decision**.

### 5.2 Technology Basis

| Technology | Role | Status |
|---|---|---|
| Swift | Native application language | Binding direction |
| SwiftUI / AppKit | Native macOS UI | Planned |
| Swift Package Manager | Core package | Current Implementation |
| mpv / libmpv | Playback engine | Established technology direction; integration architecture open |
| FFmpeg | Multimedia foundation | Established technology direction |
| HTML / CSS / TypeScript | Controller UI | Binding Decision |
| Apple WKWebView | Controller UI host | Binding Decision on macOS |
| JSON language catalogs | Controller UI localization | Binding Decision |
| libplacebo | Possible GPU path | To be evaluated |

Exact library and build configuration remains to be specified and tested.

### 5.3 Rendering Risk

Embedding libmpv in a native macOS surface is not settled.

Earlier research notes: libmpv's render API documents OpenGL; macOS OpenGL uses CGL; Apple classifies OpenGL as deprecated and recommends Metal for new graphics work; a native Metal backend for libmpv's render API was not documented in previously reviewed official material; `macvk` is an experimental Vulkan context for macOS, not a native Metal render API. Window embedding and fullscreen behavior also require practical testing.

**Technical Proposal:** Do not select a renderer yet. Build a prototype on macOS 15.7.7 and check it on macOS 27. Test playback, resizing, fullscreen, monitor changes, hardware decoding, and stability. Marker and application logic must not depend on the renderer choice.

## 6. mpv, FFmpeg, and Open-Source Dependencies

### 6.1 Principle

ShowCue uses only open-source components. Proprietary or non-redistributable components may not be part of distribution.

A compatible baseline of mpv and FFmpeg is intended to ship with the application. The application may optionally download newer versions and use them after verification.

### 6.2 Build Strategy

The complete Homebrew dependency tree of mpv is extensive and must not simply be bundled wholesale.

Instead:

- Build mpv and FFmpeg from pinned source revisions.
- Enable only required features.
- Disable optional dependencies deliberately.
- Document source revisions, build options, and local changes.
- Provide reproducible build steps.
- Include license and copyright notices.
- Never use FFmpeg builds with `--enable-nonfree`.

mpv 0.42.0 was considered as a reference in earlier research. Before production pinning, verify version, source revision, and compatibility again. See [Documentation/MPV_BACKWARD_FEASIBILITY.md](Documentation/MPV_BACKWARD_FEASIBILITY.md) for upstream source references and reverse-playback limitations.

### 6.3 Preliminary Feature Selection

| Component or feature | Assessment |
|---|---|
| mpv / libmpv | Required |
| FFmpeg | Required |
| libplacebo | Plan for and evaluate GPU path |
| VideoToolbox | Evaluate hardware decoding on macOS |
| Lua / LuaJIT | Not initially planned |
| JavaScript / MuJS | Not initially planned |
| VapourSynth | Not initially planned |
| yt-dlp | Not initially planned |
| Blu-ray / DVD | Not initially planned |
| libass / subtitles | Open Decision |
| Network playback | Open Decision |

This list is preliminary. Check effects on required formats and playback paths before disabling features.

### 6.4 Licensing

**Binding Decision:** ShowCue is licensed under **GNU GPL-3.0-or-later**. No license fees are charged for ShowCue. Forks, modifications, and redistribution are welcome under the GPL.

Dependencies must be compatible with the project license. Review actual source components and transitive dependencies individually.

- mpv is GPL-2.0-or-later by default; `-Dgpl=false` produces a reduced build without GPL-only components under LGPL-2.1-or-later. The concrete build configuration matters.
- FFmpeg is LGPL-2.1-or-later by default; enabled GPL components change the build's license.
- `--enable-nonfree` is excluded.
- Check the license of every transitive dependency.

For every distributed component document: name and version, source repository and exact revision, license, build options, local modifications, required copyright and license texts, and provided source/build instructions.

[Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md](Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md) is authoritative for this policy and must be completed before distribution.

### 6.5 Updates

Updates to mpv/FFmpeg are optional. Verify version and compatibility before activation. Preserve a previously working version for rollback where possible. Activate preferably securely and after restart.

## 7. Window and Control Concept

### 7.1 Video Window

The video window shows the video image and a minimalist playback status indicator. It has no permanently visible conventional control bar.

Status concept: green for playing, red for paused. Symbol, color, size, and position are configurable. Custom SVG symbols are intended where safe and reliable. Windowed and fullscreen modes, free positioning, and resizing are required. The mouse wheel must not accidentally change playback position.

### 7.2 Controller Window

**Binding Decision:** The Controller UI is rendered with HTML, CSS, and TypeScript in WKWebView.

Planned controls include play, pause, stop; previous and next marker; fullscreen and window modes; current position and total duration; thumbnail timeline and marker display.

Controls should be configurable in symbol, label, symbol color, background color, size, visibility, order, and position.

The Controller window can be positioned freely and optionally stay on top.

### 7.3 Multiple Monitors

Preferred scenario: video on monitor 1, controller on monitor 2. Also support both windows on one monitor, fullscreen video with controller accessible, and saving/restoring positions and sizes.

Fullscreen, Spaces, and multi-monitor behavior require practical macOS testing.

## 8. Playback and Resume

The last playback position should be saved per video file.

On reopening, behavior depends on a setting: always ask, always start at the beginning, or always resume from the last position.

When asking, show saved position and options to start at the beginning or resume. Saving position must be disableable.

Further planned settings: pause after opening; optionally open directly in fullscreen; prevent screen saver during playback; by default also prevent it while paused, optionally allow normal macOS behavior.

On macOS, an appropriate `IOPMAssertion` is intended and must be held and released according to playback state and settings.

## 9. Marker System

### 9.1 Data Model and Storage

Markers are stored per video in a separate JSON file. See [Documentation/DATA_FORMAT_MARKERS.md](Documentation/DATA_FORMAT_MARKERS.md).

**Current Implementation:** `Marker`, `MarkerVideoReference`, `MarkerDocument`, `MarkerDocumentStore`, and `MarkerCollection` exist.

A marker currently has a UUID, authoritative `timeMilliseconds`, optional name and description, and derived `timeText` in `hh:mm:ss,mmm`. `timeText` is generated from milliseconds and is not authoritative. Hours may exceed two digits. Negative marker times are rejected during decoding; the initializer currently clamps negative input to zero.

The document uses format identifier `ShowCueMarkers`, version number, video reference with filename/path, and marker list. Unknown formats and unsupported versions are rejected.

Absolute paths are unsuitable for cross-platform identity; video identification must evolve for portable archives.

### 9.2 MarkerCollection

**Current Implementation:** chronological sorting, add/remove by UUID, single next/previous navigation, update, and move.

Equal timestamps are currently accepted and sorted deterministically by UUID. This is current persistence behavior, not valid new marker data under the binding rules below. Legacy handling is an **Open Decision**.

Automatic shifting of subsequent markers in the editor is not implemented.

### 9.3 MarkerPlaybackMonitor

**Current Implementation:** a platform-independent `MarkerPlaybackMonitor` exists with phases `monitoring`, `seekingToMarker`, `pausingAtMarker`, and `pausedAtMarker`.

The monitor currently handles forward-increasing positions only. It selects the earliest marker in `(previousPosition, currentPosition]`, requests a seek, waits for seek confirmation, then requests pause. A pause is not considered complete before the seek is confirmed. It does not implement backward detection, speed modes, operation identity, cancellation, stale-confirmation rejection, or the full crossing rule below.

### 9.4 Marker Rules

#### Validation for New or Modified Marker Data — Binding Decision

- Playback position starts at `0 ms`; a marker at `0 ms` is invalid.
- The earliest permitted marker position is `1,000 ms`. It may be configured upward, never below `1,000 ms`.
- The minimum distance between markers is `500 ms`. It may be configured upward, never below `500 ms`.
- Core enforces these constraints, not only the UI.
- Equal timestamps are excluded from valid new or modified marker data.
- A new marker violating minimum distance is automatically corrected forward or backward where a valid position exists.
- Existing markers must never be silently moved when creating a marker.
- If no valid position exists, rejection includes a meaningful reason.

**Open Decision:** the exact deterministic auto-correction algorithm and tie-breaking. **Open Decision:** handling of legacy marker documents that violate these rules. Legacy data must not be assumed to migrate, be corrected, be rejected, be deleted, or be rewritten automatically.

#### Playback Marker Handling — Binding Decision

- Normal playback runs at exactly `1x` and considers markers.
- If one position update shows that multiple markers were crossed, select the first marker encountered in playback direction: earliest crossed marker chronologically during forward playback, latest during backward playback. Never skip it in favor of a later marker.
- If playback has already passed the selected marker when crossing is detected, correct playback to that marker before or as part of the marker-triggered pause.
- Later crossed markers remain detectable after correction and resume.
- Marker handling during normal playback is symmetric in both directions; backward movement uses reverse chronological order.
- If continuous backward playback at `1x` is implemented, it is normal playback with symmetric marker handling. Its technical implementation and feasibility remain conditional; direct backward marker navigation remains mandatory regardless.
- Ordinary Fast Forward and Fast Backward completely ignore markers; no automatic detection or marker-triggered pause occurs.
- Ordinary fast speeds are `2x`, `4x`, `8x`, and `16x` only.
- Any supported speed above `1x` is Fast Forward in forward direction and Fast Backward in backward direction.
- Marker-aware Fast Navigation is distinct from ordinary fast playback: it plays continuously through the media at the selected speed until the next marker in the current direction is reached, then pauses. It is not a direct seek.
- Marker-aware Fast Navigation considers markers and is subject to the same crossing reliability. Forward supports `2x`, `4x`, `8x`; backward intends `2x`, `4x`, `8x` subject to technical feasibility.
- Direct marker navigation is a seek operation, not continuous playback. It jumps to the first, second, or third next or previous marker and ignores intervening markers.
- Direct marker navigation pauses at the destination by default. A setting controls pause behavior; default remains pause.
- Continuous backward playback modes may be deferred if disproportionately complex or unreliable. This does not affect mandatory direct backward navigation.
- Manual timeline seeking ignores markers on the skipped path and remains distinct from explicit marker navigation.
- After a marker-triggered pause, playback behaves like an ordinary manually paused session.

**Open Decision:** correction sequence details, direct-navigation boundary semantics, behavior when marker-aware navigation reaches media start/end without another marker, fallback behavior if continuous reverse modes are deferred, and settings persistence/validation above hard floors.

### 9.5 Keyboard Assignments — Binding Decision

The following table is the single authoritative assignment for marker navigation and marker-aware fast navigation. Former Marker-Skip defaults are superseded.

| Key | Mode | Speed | Behavior |
|---|---|---:|---|
| `1` | Direct marker navigation | — | Jump to next marker |
| `2` | Direct marker navigation | — | Jump to second next marker |
| `3` | Direct marker navigation | — | Jump to third next marker |
| `Shift + 1` | Direct marker navigation | — | Jump to previous marker |
| `Shift + 2` | Direct marker navigation | — | Jump to second previous marker |
| `Shift + 3` | Direct marker navigation | — | Jump to third previous marker |
| `4` | Marker-aware Fast Forward | 2x | Play continuously to next marker, then pause |
| `5` | Marker-aware Fast Forward | 4x | Play continuously to next marker, then pause |
| `6` | Marker-aware Fast Forward | 8x | Play continuously to next marker, then pause |
| `Shift + 4` | Marker-aware Fast Backward | 2x | Intended: play continuously to previous marker, then pause |
| `Shift + 5` | Marker-aware Fast Backward | 4x | Intended: play continuously to previous marker, then pause |
| `Shift + 6` | Marker-aware Fast Backward | 8x | Intended: play continuously to previous marker, then pause |

No keyboard assignments are implemented.

### 9.6 User-Command Interruption and Replacement — Binding Decision

Any new key press or user command during active direct marker navigation or marker-aware Fast Navigation terminates that operation. Pending asynchronous transitions and marker actions from the previous operation must be cancelled or invalidated. The new command takes precedence and is processed by its own behavior. No delayed or stale action may execute after the new command takes effect.

This applies to both navigation families, both directions, and commands including play, pause, stop, manual timeline seek, another direct-navigation command, another marker-aware fast-navigation command, ordinary Fast Forward, and ordinary Fast Backward.

**Current Implementation:** not implemented; the monitor has no operation identity or cancellation path. **Open Decision:** cancellation protocol, timeout policy, stale/duplicate confirmation handling, and adapter versus session responsibility.

### 9.7 Asynchrony and Robustness

The Core monitor is not a complete mpv integration. To implement or evaluate: timeouts and errors for missing seek/pause confirmations; unambiguous association of engine events with requested actions; distinction between manual seek, speed change, marker navigation, and normal playback; end-of-file, cancellation, and media change; consistent recovery.

**Technical Proposal:** operation generation/token handling may invalidate stale confirmations and delayed updates; exact design remains open.

An arbitrary millisecond position does not guarantee an exactly displayable video frame. The data model and requested seek time remain precise; display depends on frame boundaries and decoder/seek behavior.

### 9.8 Marker Types and Speaker Notes

**Planned product direction, not implemented:** two marker types exist: pause markers stop playback at the marker; hint markers show a speaker note without stopping playback. Both may contain a note; a pause marker without a note does not change the currently displayed hint.

Notes are stored as Markdown. Display defaults to the Controller; optionally the same view may appear in a separate third window. Both views mirror the same timeline state.

Note view: current hint includes title, timestamp, heading, and Markdown details; next hint includes title, timestamp, and heading, visually distinct from current.

Position logic: recompute the current hint for every position change. Currently the current hint is the last marker at or before the position that has a note, regardless of marker type. The next hint is the next marker after the position with a note. Markers without notes are ignored for hint resolution. Normal playback progress uses a green dot; manual timeline positioning uses orange marking of the last valid hint. Jumping past multiple hints shows the last hint before the target; jumping before the first note marker shows no current hint. Display stays bound to timeline position and is not held independently.

Playback integration must distinguish normal progress from manual positioning. Hint resolution is position-based and must not depend on marker events emitted during a seek.

Data model and migration: extend model with type and optional note fields; exact structure is **Open Decision**. For that future marker-type and note extension, existing marker files require versioned migration; old markers should become pause markers by default to preserve behavior. This is separate from the **Open Decision** on legacy documents that violate the minimum-position and minimum-distance constraints. Default formatting, colors, symbols, and sizes are open and intended to be theme-configurable.

**Open Decision:** tie-breaking for multiple note markers at identical timestamps. Existing UUID ordering is deterministic, but its semantic meaning for note display is undefined; new valid marker data excludes equal timestamps.

## 10. Marker Management and Editor

A standalone marker manager is planned to edit marker files independently of playback.

Planned features: import markers, display/select markers, shift marker times, optionally shift following markers by the same difference, add/delete markers, save changes, and preferably undo/redo.

External import formats remain open.

## 11. Thumbnail Timeline

A timeline with temporally accurate thumbnails is planned: current position as a vertical line, automatic scrolling to keep it visible, markers shown on the timeline, no click interaction in the first stage, and configurable thumbnail intervals including tenths of a second (for example 0.1 / 0.5 / 1 / 2.5 / 5 / 10 seconds).

**Open Decisions:** thumbnail generation, cache strategy and memory limit, cache cleanup, and behavior for very long videos or high thumbnail density.

## 12. Themes

### 12.1 Concept

Themes are managed as JSON metadata with assets. They should be editable and exchangeable without recompilation.

Configurable: control icons and labels; symbol and background colors; sizes, visibility, order, and position; video-window status indicator; note view and its symbols/colors; optional custom SVG assets where safe and reliable.

Feather Icons were mentioned as a possible starting point; no final decision.

### 12.2 Styling and UI Technology

**Binding Decision:** The Controller UI is HTML, CSS, and TypeScript inside WKWebView. Web CSS is therefore a legitimate presentation mechanism inside that UI.

**Open Decision:** how theme data applies across WKWebView Controller UI and native surfaces such as the video-window indicator or optional note window. A shared theme schema, native theme mechanism, CSS subset or variables, asset handling, grammar, selectors, error reporting, default styles, and default values remain to be designed. Do not assume a complete CSS browser for native surfaces or a bundled browser engine.

## 13. Marker-Skip

**Open Decision — not implemented and not approved for implementation.**

The former plan proposed keyboard shortcuts with defaults `1`–`5`. Those assignments are superseded and invalid. Marker-Skip remains separate from direct marker navigation and marker-aware Fast Navigation and must not be silently removed, merged into another mode, or given guessed shortcuts.

Technical assessment points from the old concept, not confirmed requirements: freely assignable keys to skip the next X encountered markers; key press starts playback and activates skipping; markers rather than seconds are counted; after X skipped markers the next pauses normally; status indicator in the video window tied to actual marker events rather than time intervals or position differences.

**Open Decisions:** whether Marker-Skip remains a separate feature; its scope and workflow; interaction with new navigation modes; status/progress indication; future non-conflicting shortcuts.

## 14. Cross-Platform Import and Export

A versioned, platform-independent ShowCue archive in ZIP format is planned.

Possible content: manifest, markers, portable settings, themes and assets, metadata.

Requirements: no platform-dependent absolute paths as portable identity; store OS-specific window positions and integration data separately; ignore or replace them on import; preview additions/overwrites; versioned formats and migrations; conflict handling and backup of existing data.

## 15. Documented Implementation Status

**Current Implementation snapshot:** verify against the current repository before further implementation. The following was verified on 29 December 2026.

### 15.1 Repository

Project path: `~/Developer/ShowCue`
Main branch: `main`

Actual relevant structure:

```text
ShowCue/
├── .gitignore
├── AGENTS.md
├── CONCEPT_PAPER.md
├── CONTRIBUTING.md
├── LICENSE
├── PROJECT_HANDBOOK.md
├── readme.md
├── Documentation/
│   ├── ARCHITECTURE.md
│   ├── CONTROLLER_API.md
│   ├── DATA_FORMAT_MARKERS.md
│   ├── LOCALIZATION.md
│   ├── MPV_BACKWARD_FEASIBILITY.md
│   └── OPEN_SOURCE_AND_DEPENDENCIES.md
├── Core/
│   ├── Package.swift
│   ├── readme.md
│   ├── Sources/ShowCueCore/
│   │   ├── ShowCueCore.swift
│   │   └── Markers/
│   │       ├── Marker.swift
│   │       ├── MarkerCollection.swift
│   │       ├── MarkerDocument.swift
│   │       ├── MarkerDocumentStore.swift
│   │       ├── MarkerPlaybackMonitor.swift
│   │       └── MarkerPlaybackSettings.swift
│   └── Tests/ShowCueCoreTests/ShowCueCoreTests.swift
└── ShowCue.xcworkspace
```

Empty platform/resource directories may exist. Verify structure at each handoff.

### 15.2 Core Components

**Current Implementation:** marker data model, JSON document format and version validation, JSON storage/loading, `MarkerCollection`, `MarkerPlaybackMonitor`, and `MarkerPlaybackSettings`.

`MarkerPlaybackSettings` still contains `considerMarkersDuringFastForward` and `considerMarkersDuringFastBackward`. Both default to `false` and are unused by the monitor. Under the binding mode model they are obsolete and are recommended for later removal; they are not active governing options.

`Core/Package.swift` uses Swift tools version 6.2 and `.macOS(.v15)`.

### 15.3 Tests

**Tested:** On 29 December 2026, from `Core/`, `swift build` completed successfully and `swift test` executed 17 tests with 0 failures. Coverage includes time formatting, JSON round-trip and `timeText` regeneration, invalid format/version, save/load, sorting/management, basic forward marker crossing, seek-confirmed-before-pause, ignoring updates while paused at a marker, and resume.

No tests cover minimum marker constraints, new-marker correction/rejection, backward detection, multi-marker crossing selection and correction, mode-aware navigation, keyboard handling, command interruption, cancellation, or stale confirmations. The count and result are historical snapshots and must be rechecked after code changes.

### 15.4 Not Implemented or Not Confirmed

**Current Implementation:** no native macOS application shell or video window; no WKWebView Controller host or HTML/CSS/TypeScript UI; no Playback Interface implementation; no mpv adapter or libmpv integration; no rendering prototype or hardware decoding integration; no Controller API; no localization; no timeline/thumbnail generation; no marker editor; no theme system; no import/export archive; no resume-position storage; no screen-saver integration; no Marker-Skip; no marker types or versioned migration; no note resolution or note view; no new binding marker rules or directional crossing behavior; no keyboard commands or command interruption.

## 16. Development Environment and Workflow

### 16.1 Environment Snapshot

- Development user: `spr`.
- Project: `/Users/spr/Developer/ShowCue`.
- Xcode: `/Applications/Xcode.app`, Xcode 26.3.
- Swift 6.2.4; macOS SDK 26.2; Git 2.50.1; Apple Silicon.

A normal development user `spr` and separate admin user `admin.user` are intended. `spr` is deliberately not in sudoers; administrative work uses the admin account.

### 16.2 Preferred Workflow

- Terminal for directory structure, documentation, SwiftPM builds, and tests.
- Xcode for Swift code, navigation, debugging.
- Small, traceable steps.
- Build and test after each completed step.
- Commit only after verification and explicit user approval.
- No unclear dependency or build configuration changes.
- Never claim build/test success without executing and verifying the command.

Core commands, verified from the `Core/` directory:

```bash
cd Core
swift build
swift test
```

From the repository root, `swift test` is not the verified package command. There is no lint, format, or typecheck script configured. Do not invent one.

### 16.3 Git and Commit History

Historical notes only: repository initialized on `main`; commit `100e315` (`Implement marker data model and JSON storage`); commit `2cdea0c` (`Add GNU GPL-3.0-or-later license`). Other commits are not fully documented here. A clean working tree at one earlier time does not imply current status. Verify current Git status and files before changes.

## 17. Recommended Next Work

This is a **Technical Proposal** sequence, subject to repository review and approval.

1. **Documentation reconciliation:** keep English project docs, architecture, API/localization proposals, and implementation status aligned.
2. **Core marker rules and crossing reliability:** implement and test constraints for new/modified marker data, correction/rejection, directional crossing, corrective positioning, symmetric handling, and legacy-document policy after that decision is made.
3. **Interruption and async command design:** define operation identity, invalidation, stale confirmations, cancellation, and timeout behavior.
4. **Playback architecture:** design an engine-neutral abstraction if approved; evaluate whether a separate Playback Interface is useful and where it belongs.
5. **mpv reverse-playback feasibility spike:** test documented risk areas before committing to continuous reverse playback.
6. **mpv adapter and robustness:** initialize/configure libmpv, open/close media, asynchronous commands/properties/events, confirmation mapping, errors, cancellation, media changes.
7. **Controller API design:** finalize contract and local WKWebView bridge within approved boundary constraints.
8. **Rendering prototype:** test macOS 15.7.7 and macOS 27; playback, resizing, fullscreen, monitor changes, hardware decoding, stability.
9. **Native app shell and controller:** video window, WKWebView host, basic controls, window/monitor management.
10. **Localization-ready Controller UI:** implement JSON catalog system and English catalog before additional languages.
11. **Timeline and marker tools:** load/save markers, connect marker monitoring to confirmed events, timeline, thumbnails, editor.
12. **Themes and remaining features:** after theme architecture is decided; marker types/notes/migrations; portable archives.

Sequence may change after repository review and feasibility findings.

## 18. Open Decisions and Risks

- mpv/libmpv reverse-playback feasibility, achievable speeds, marker latency/crossing reliability, corrective accuracy, audio and hardware-decoding limits.
- Exact playback integration architecture and adapter placement.
- Whether a separate Playback Interface exists; its boundaries, type design, packaging, responsibilities.
- Final Controller API versioning, schemas, events, state synchronization, correlation, errors, transport, cancellation lifecycle.
- Network transport, remote server architecture, authentication, pairing, encryption, remote-access policy. No network server currently exists; this is scope, not a binding prohibition.
- Exact WKWebView bridge/security implementation.
- Localization catalog schema, key organization, interpolation/plural conventions, web directory placement.
- Marker auto-correction algorithm, deterministic tie-breaking, settings persistence and validation above hard floors.
- Legacy marker document handling and whether format version changes; equal timestamps in legacy data.
- Exact direct-navigation boundary behavior; marker-aware navigation with no target marker; fallback if reverse modes deferred.
- Asynchronous cancellation/timeouts/duplicate confirmations and session coordination.
- Marker-Skip feature retention, scope, workflow, indication, shortcuts.
- Theme architecture across WKWebView and native UI.
- Final macOS rendering backend; exact mpv/FFmpeg/libplacebo versions and build options; full transitive license review.
- Subtitle/libass support; network playback; cross-platform video identity; external marker import formats; thumbnail cache; SVG safety; fullscreen/Spaces behavior; Linux UI/system integration.

## 19. Collaboration Rules for a New Chat

At the start of a session: read this handbook and the concept paper; check current repository when code work is involved; distinguish decision, implementation, test, proposal, and plan; do not re-ask documented decisions; ask targeted questions instead of guessing; make small changes; execute builds/tests after implementation; update handbook and related docs when decisions/status change; report current state, open items, and next step.

A new chat can continue conceptual work from this document. Reliable code work also requires the current repository; documentation alone does not prove current files or Git state.

## 20. Summary

ShowCue is a native, professional slideshow-based multimedia player. Native Core owns playback application logic; playback technology direction is mpv/libmpv with FFmpeg. Video output and Controller UI are separate. The Controller UI uses HTML, CSS, and TypeScript in Apple's WKWebView and communicates only through a clearly defined, transport-flexible Controller API. English is the initial, reference, and fallback language; Controller UI localization uses per-language JSON catalogs with stable keys. Remote control is a possible future extension, not a committed v1 feature. A separate Playback Interface is a proposed architecture option until explicitly approved.

Time-based markers control pauses; note markers and Markdown speaker notes are planned. Theme support remains to be designed across WKWebView and native surfaces.

The first platform is macOS 15+ on Apple Silicon; Linux is next, Windows optional. The Core currently contains basic marker models, JSON storage, collection, and a forward-only monitor. It does not yet enforce the new marker constraints or directional crossing, and it has no speed-mode, command-interruption, or stale-cancellation support. Controller API, WKWebView UI, localization, mpv integration, and rendering are not implemented.

**Central architectural principle:** ShowCue must not become inseparably coupled to mpv, a particular rendering backend, or one platform. Controller UI, Controller API, native application logic, playback integration, rendering, and platform integration remain clearly separated.
