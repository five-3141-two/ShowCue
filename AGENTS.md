# AGENTS.md

## Project Purpose and Scope

ShowCue is an independent, native desktop multimedia player for slideshow-based presentations and video shows. It separates native video output from a dedicated Controller UI and uses time-based markers for pauses, navigation, and speaker notes.

The first platform is macOS 15+ on Apple Silicon. Linux is the next major platform stage; Windows is an optional later evaluation. The application is open source under GNU GPL-3.0-or-later.

## Sources of Truth and Documentation Hierarchy

1. Current source code and successfully executed tests describe actual implementation status, but do not override approved product or architecture decisions.
2. [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md) is the central binding handbook for product decisions, architecture, marker and playback rules, implementation status, and next work.
3. [CONCEPT_PAPER.md](CONCEPT_PAPER.md) is the concise product introduction and does not replace the handbook.
4. Older chats and earlier document versions are supporting history only.

Supporting references:

- [Documentation/ARCHITECTURE.md](Documentation/ARCHITECTURE.md) — target architecture and component boundaries.
- [Documentation/CONTROLLER_API.md](Documentation/CONTROLLER_API.md) — Controller API direction, technical proposals, and open questions.
- [Documentation/LOCALIZATION.md](Documentation/LOCALIZATION.md) — localization architecture and open conventions.
- [Documentation/MPV_BACKWARD_FEASIBILITY.md](Documentation/MPV_BACKWARD_FEASIBILITY.md) — upstream reverse-playback evidence and proposed spike.
- [Documentation/DATA_FORMAT_MARKERS.md](Documentation/DATA_FORMAT_MARKERS.md) — marker JSON format, current validation, and open legacy handling.
- [Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md](Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md) — licensing and dependency policy.
- [LICENSE](LICENSE), [readme.md](readme.md), and [CONTRIBUTING.md](CONTRIBUTING.md) — license, overview, and contribution workflow.

All project documentation must be written in English. Code identifiers, file and directory names, paths, branches, commits, comments, logs, and error messages must be English without umlauts.

## Status Labels

Use the handbook's distinctions consistently:

- **Binding Decision** — approved product or architectural requirement.
- **Current Implementation** — behavior present in source; does not imply completeness.
- **Tested** — verified by an executed test; state scope and date.
- **Technical Proposal** — suggested design, not approved.
- **Technical Feasibility Finding** — technical evidence, distinct from product intent.
- **Open Decision** — unresolved choice.
- **Risk** — identified uncertainty requiring investigation.

Never present a Technical Proposal as a Binding Decision, planned behavior as Current Implementation, or an unverified capability as proven.

## Binding Product and Architecture Decisions

- ShowCue is a native macOS application. The Controller UI uses HTML, CSS, and TypeScript inside Apple's `WKWebView`; no custom or bundled browser engine is intended.
- Native Core owns playback-related application logic and domain rules. Core is platform-independent: no SwiftUI, AppKit, WebKit, mpv/libmpv, rendering, window management, network transport, or localized display strings.
- The Controller UI communicates only through a clearly defined Controller API and must not access internal Swift or mpv details, unrestricted native functionality, or arbitrary filesystem access.
- The Controller API boundary must preserve future transport flexibility. API versioning, schemas, events, state synchronization, correlation, error formats, transport, cancellation lifecycle, and WKWebView bridge details remain Technical Proposals or Open Decisions.
- `mpv`/`libmpv` together with FFmpeg is the established intended playback technology direction. Exact integration architecture and adapter placement remain open.
- A separately named or independently packaged **Playback Interface** is only a proposed target-architecture component. Its type design, module boundaries, location, packaging, and responsibilities are not approved. Regardless of internal structure, Controller UI/API must remain separated from internal playback implementation.
- Remote control from another device is a possible future extension, not a committed v1 feature. No network server currently exists; this is implementation scope, not a binding prohibition on future network support. Network transport, server architecture, authentication, pairing, encryption, and remote-access policy are open.
- Localization is binding around one JSON catalog per Controller UI language, English (`en`) as reference and fallback, stable language-independent keys, no hardcoded user-facing UI strings, missing-key fallback and development/testing diagnostics, interpolation, pluralization, separate locale formatting, and layout tolerance. Core and API return identifiers and structured parameters. Exact catalog schema, syntax, directory layout, and locale selection remain open.
- The final macOS rendering backend and the theme model across WKWebView and native surfaces remain open.
- macOS is first with SwiftUI/AppKit platform integration; Linux is next; Windows is optional later.

## Binding Marker and Playback Rules

Authoritative details and the complete keyboard table are in [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md) §9. Preserve these rules:

- For newly created or modified marker data, Core enforces a minimum position of `1,000 ms` and minimum marker distance of `500 ms`. Both settings can be raised but never reduced below those floors. Equal timestamps are excluded from valid new/modified data.
- New markers violating minimum distance are corrected automatically where a valid position exists. Existing markers must never be silently moved. If no valid position exists, reject the operation with a meaningful reason. The correction algorithm and tie-breaking are Open Decisions.
- Handling of existing or legacy marker documents that violate the new constraints is an Open Decision. Do not assume or implement automatic migration, correction, rejection, deletion, rewriting, or silent movement. Whether a format version change is needed is also open.
- Normal forward playback is `1x` and considers markers. If one position update crosses multiple markers, select the first encountered marker in playback direction: earliest chronologically forward, latest chronologically backward. Correct playback to that marker before or as part of the marker-triggered pause if it has already been passed. Later crossed markers remain detectable after correction and resume.
- Normal backward playback at `1x`, if implemented, has symmetric marker handling in reverse chronological order. Its availability is subject to technical feasibility; direct backward marker navigation remains mandatory regardless.
- Ordinary Fast Forward and Fast Backward use only `2x`, `4x`, `8x`, and `16x` and ignore markers completely.
- Marker-aware Fast Navigation is continuous playback that pauses at the next marker in playback direction. Forward supports `2x`, `4x`, `8x`; backward intends `2x`, `4x`, `8x`, subject to technical feasibility.
- Direct marker navigation is a seek to the first, second, or third next or previous marker and pauses at the destination by default. It ignores intervening markers. Manual timeline seeking also ignores markers on the skipped path.
- Any new user command during active direct marker navigation or marker-aware Fast Navigation terminates the old operation, invalidates pending asynchronous actions, and takes precedence. No stale or delayed action may execute afterward.
- The handbook keyboard table is authoritative. Former Marker-Skip defaults `1`–`5` are superseded. Marker-Skip remains a separate, open-scoped feature with no assigned replacement shortcuts.
- Continuous reverse playback is not proven. Upstream mpv documentation reports fragility, performance and resource costs, codec/hardware limitations, and emulated backward decoding. No ShowCue-specific feasibility test has been executed; a focused spike is a Technical Proposal.

## Current Implementation Status

Verify the repository before relying on this snapshot. Verified on 29 December 2026 from the actual source tree:

- Swift package at `Core/` (`ShowCueCore`), Swift tools 6.2, macOS 15, no external dependencies.
- Implemented: `Marker`, `MarkerVideoReference`, `MarkerDocument`, `MarkerDocumentStore`, `MarkerCollection`, `MarkerPlaybackSettings`, and a forward-only `MarkerPlaybackMonitor`.
- Marker decoding rejects negative timestamps and unsupported document format/version; the initializer clamps negative values to zero. Current code still accepts zero timestamps, positions below `1,000 ms`, distances below `500 ms`, and equal timestamps. `MarkerCollection` sorts equal timestamps by UUID. None of the new binding marker constraints are enforced yet.
- `MarkerPlaybackMonitor` handles only increasing forward positions, selects the earliest marker in `(previous, current]`, requests a seek, waits for seek confirmation, then requests pause. It has no backward handling, speed modes, operation identity, cancellation, or stale-confirmation rejection.
- `MarkerPlaybackSettings` still contains unused `considerMarkersDuringFastForward` and `considerMarkersDuringFastBackward` flags. They are obsolete under the binding mode model and recommended for later removal; they are not active governing options.
- Not implemented: native macOS application shell, WKWebView Controller host, Controller UI, Controller API, localization, mpv adapter/integration, rendering prototype, timeline, marker editor, theme system, import/export archive, keyboard handling, command interruption, marker types/notes, and all new directional marker rules.

## Verified Build and Test Commands

Run SwiftPM from the `Core/` working directory, not the repository root:

```bash
cd Core
swift build
swift test
```

Last verified result: `swift build` succeeded and `swift test` executed 17 tests with 0 failures. Repository-root `swift test` is not a verified package command. There is no configured lint, format, typecheck, or Xcode application-target build command; do not invent one.

## Dependency and License Requirements

- Project license is GNU GPL-3.0-or-later; do not modify [LICENSE](LICENSE). All bundled components must be open source and license-compatible with GPL-3.0-or-later. No proprietary or non-redistributable components.
- FFmpeg builds using `--enable-nonfree` are prohibited. mpv/FFmpeg source revisions, build options, local changes, licenses, copyright notices, and reproducible build instructions must be recorded before distribution.
- Do not add dependencies, frameworks, build tools, web tooling, or external services without explicit approval and license review. The JSON-catalog localization architecture is binding; using built-in JSON loading and formatting without a third-party library is only a Technical Proposal, and no such dependency is selected.

## Development Workflow and Code Quality

- Before modifying files, inspect relevant sources, current documentation, and Git status. Preserve all existing staged, unstaged, and untracked user changes; never discard unrelated work.
- Make small, traceable, verifiable changes. Run relevant builds and tests after changes. Never claim a command or test passed unless executed and verified; report actual results and remaining limitations.
- Do not commit, push, merge, rebase, reset, or otherwise alter Git history or staging without explicit approval.
- Keep changes within the authorized scope. Do not expand scope silently or perform unrelated cleanup.
- Update the handbook and relevant documentation whenever decisions, behavior, or implementation status change. Keep documentation English and labels accurate.
- Do not claim planned or proposed behavior is implemented. When real state is unclear, inspect source and tests instead of relying on stale notes.

## Unclear Requirements, Contradictions, and Open Work

- If authoritative documents conflict with each other or with source/tests, do not silently resolve the conflict. Record the discrepancy, report it, and ask for clarification; mark unresolved product or architecture matters as Open Decisions.
- Do not reopen approved decisions or introduce new binding product/architecture decisions independently. Use Technical Proposal for suggested designs.
- Keep open technical matters open unless explicitly decided, including reverse-playback feasibility and fallback, Controller API design, Playback Interface structure, localization schema, marker auto-correction algorithm, legacy marker handling, direct-navigation boundaries, async cancellation design, theme architecture, and rendering backend.
- Treat repeated discussion or a technical finding as not changing product intent. Report current state, open items, and the next concrete step at handoff.
