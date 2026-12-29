# ShowCue — Architecture

## Purpose and Status

This document describes ShowCue's target architecture and boundaries. Binding rules are recorded in [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md); this document explains how components relate. Unless marked otherwise, components beyond the existing Swift Core are planned, not implemented.

Status labels follow the handbook: **Binding Decision**, **Current Implementation**, **Tested**, **Technical Proposal**, **Technical Feasibility Finding**, **Open Decision**, and **Risk**.

## Product and Platform Direction

ShowCue is a native desktop multimedia player for slideshow-style presentations.

**Binding Decision:** macOS 15+ on Apple Silicon is the first platform. Linux is the next major platform stage; Windows is an optional later evaluation. Future platforms use appropriate native interfaces and system integrations while sharing portable data and application logic where practical.

## Component Model

### ShowCue Core — Binding Decision

Core is platform-independent application logic. It owns markers, marker collections, marker validation, playback-related application rules, settings, data models, and future theme/import-export models.

Core must not contain mpv/libmpv types, SwiftUI/AppKit/WebKit dependencies, window management, network transport, or localized display strings. It uses stable identifiers and structured parameters for errors and state.

**Current Implementation:** only the marker model, JSON document/storage, collection, forward-only playback monitor, and settings types exist in `Core/`.

### Native Application and Platform Integration — Binding Decision

The native macOS layer owns the application shell, video window, native rendering integration, WKWebView hosting, native menus/dialogs, filesystem selection, settings persistence, multi-monitor/fullscreen behavior, system assertions, and platform-native localization resources.

The native layer selects authorized media files. Controller UI never gets arbitrary filesystem access.

**Current Implementation:** no application target exists.

### Controller API — Binding Decision

The Controller UI communicates through a clearly defined Controller API. The API isolates presentation from internal Swift and mpv implementation details and is designed with future transport flexibility in mind.

Binding direction only:

- Local WKWebView Controller UI is a client.
- Controller UI must not access internal Swift types, mpv, or unrestricted native functionality.
- External remote control is a possible future extension, not a committed v1 feature.

**Technical Proposal / Open Decision:** API versioning, request/response schemas, event model, state synchronization, correlation identifiers, error structure, transport, cancellation lifecycle, WKWebView bridge mechanics, and future remote server/authentication/encryption/pairing design. See [CONTROLLER_API.md](CONTROLLER_API.md).

No network server or remote client currently exists. This is current implementation scope, not a binding prohibition on future network support.

### Controller UI — Binding Decision

The Controller UI is built with HTML, CSS, and TypeScript and hosted in Apple's WKWebView on macOS. No custom or bundled browser engine is intended.

It renders state received through the Controller API, sends commands through that API, and localizes presentation through JSON catalogs. It does not implement marker or playback business rules.

**Current Implementation:** no Controller UI exists.

### Playback Integration — Proposed Structure

**Binding Decision:** the native Core owns playback-related application logic; mpv/libmpv together with FFmpeg is the established intended playback technology direction; Controller UI/API must remain separated from internal playback implementation.

**Technical Proposal / Open Decision:** a separately named or independently packaged **Playback Interface** may be used as an engine-neutral boundary. Its exact type design, module boundaries, location, packaging, and responsibilities are not approved. The same applies to precise adapter placement and how mpv events are represented.

A proposed relationship may be shown as:

```text
Controller UI (WKWebView)
        |
        v
  Controller API
        |
        v
Native application / session logic
        |
        +--> Core domain rules
        |
        +--> Proposed Playback Interface (not approved)
                    |
                    v
             mpv adapter / libmpv
```

This diagram is a Technical Proposal for orientation, not a binding package layout.

### Rendering — Open Decision

Rendering remains separate from Controller API and domain logic. The final macOS renderer is open. A future native prototype should evaluate embedding, resizing, fullscreen, monitor changes, hardware decoding, and stability on the supported macOS versions. Renderer decisions must not leak into marker rules or Controller API schemas.

## Playback Modes and Marker Handling

The following are **Binding Decisions**; detailed rules and keyboard assignments are in [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md).

- Normal forward playback is exactly 1x and considers markers.
- Normal backward playback at 1x, if implemented, has symmetric marker handling and reverse chronological order. Its availability is subject to technical feasibility.
- Ordinary Fast Forward/Backward use 2x, 4x, 8x, or 16x and ignore markers completely.
- Marker-aware Fast Navigation is distinct continuous playback: forward at 2x/4x/8x and intended backward at 2x/4x/8x; it pauses at the next marker in playback direction. Backward availability is subject to feasibility.
- Direct marker navigation is a seek to the first/second/third next or previous marker, pauses by default, and is mandatory in both directions.
- Manual timeline seeks ignore markers on the skipped path.
- When one position report crosses multiple markers, select the first encountered marker in playback direction: earliest chronologically forward, latest chronologically backward. Correct playback to that marker before or as part of pausing if it has been passed. Later markers remain detectable after correction and resume.
- Any new user command terminates active direct or marker-aware navigation and invalidates pending asynchronous actions from the previous operation.

The Core currently implements only basic forward crossing detection. It does not enforce the binding minimum-position/distance constraints, directional crossing/correction, mode rules, or interruption behavior.

## Security and Isolation Boundaries

Binding requirements and scope:

- Controller UI must not access Swift/Core/mpv internals directly.
- Controller UI sends commands only through the Controller API.
- Native code validates controller input before affecting playback or data.
- File selection remains native and user-driven.
- Core and API expose stable identifiers and structured parameters, not UI display text.
- External remote control is a possible future extension, not a committed v1 feature.

Technical Proposals or Open Decisions:

- Specific WKWebView message bridge and script handling.
- Navigation restrictions, CSP, asset loading, and origin checks.
- Payload size/rate limits and validation details.
- Network transport, future remote server architecture, authentication, pairing, encryption, and remote-access policy.
- Specific API schemas and error shapes.

## Marker Data and Solution Scope

**Binding Decision:** new or modified marker data must satisfy the `1,000 ms` minimum position and `500 ms` minimum distance in Core, with upward-only configuration. New markers that violate distance are corrected where possible; existing markers are never silently moved; no valid placement is rejected with a meaningful reason.

**Open Decision:** deterministic correction algorithm, settings persistence/validation above the floors, legacy documents that violate the constraints, equal timestamps in legacy data, and whether a format version change is needed. No automatic migration, deletion, rejection, or rewriting of legacy files is approved. See [DATA_FORMAT_MARKERS.md](DATA_FORMAT_MARKERS.md).

## Localization Architecture

**Binding Decision:**

- English is initial, reference, and fallback language.
- Controller UI uses one JSON catalog per language and stable language-independent keys.
- Missing active-locale keys fall back to English; missing English keys produce a development/testing diagnostic.
- Interpolation, pluralization, and separate locale-specific formatting are supported from the beginning.
- Layouts tolerate differing text lengths.
- Core and Controller API return identifiers and structured values, not display strings.
- Native macOS UI may use Apple's native localization resources separately.

**Technical Proposal / Open Decision:** exact catalog schema, key layout, placeholder/plural syntax, directory location, and locale selection. See [LOCALIZATION.md](LOCALIZATION.md).

## mpv Reverse-Playback Feasibility

**Technical Feasibility Finding:** mpv exposes reverse direction and speed controls, but official documentation describes backward playback as fragile, file-dependent, slower, resource-intensive, and incompatible with several codecs and hardware-decoding paths. It does not guarantee real-time reverse speeds or reliable marker-update behavior.

No empirical ShowCue test has been performed because no mpv integration or test harness exists.

**Technical Proposal:** conduct a focused proof-of-concept before committing to continuous backward support. It must cover reverse speeds, real-time reliability, media/codec compatibility, position latency and crossing detection, corrective seek/pause accuracy, resource/hardware limits, cancellation, and audio. See [MPV_BACKWARD_FEASIBILITY.md](MPV_BACKWARD_FEASIBILITY.md).

Reverse uncertainty does not change direct backward marker navigation, which remains mandatory.

## Data Formats and Portable Data

- Marker JSON is versioned (`ShowCueMarkers`, v1); `timeMilliseconds` is authoritative and `timeText` is derived. See [DATA_FORMAT_MARKERS.md](DATA_FORMAT_MARKERS.md).
- Cross-platform import/export archives, portable video identity, and migrations remain planned.
- Changes to persisted formats require explicit decisions, versioning, migrations, and tests before implementation.

## Current Implementation Summary

**Current Implementation:** `ShowCueCore` is a SwiftPM library under `Core/` with marker models, storage, collection, settings, and a forward-only monitor. No native app, Controller API, WKWebView host, Controller UI, localization, mpv adapter, rendering, marker editor, timeline, theme system, or import/export archive exists.
