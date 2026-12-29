# ShowCue

**Professional Slideshow-Based Multimedia Player**

ShowCue is an open-source multimedia player designed for professional slideshow presentations and video-based shows.

## Project Goals

- Minimalist native video playback window
- Separate, configurable Controller UI
- Precise marker management and navigation
- Automatic playback pause at configured markers
- Thumbnail-based timeline
- Multi-monitor support
- Customizable controls, themes, and status indicators
- Portable settings, markers, and themes
- Cross-platform architecture

## Architecture Direction

ShowCue is a native macOS application. Native Core owns playback application logic, and mpv/libmpv together with FFmpeg is the established intended playback technology direction. Video output and rendering remain native.

The Controller UI is implemented with HTML, CSS, and TypeScript in Apple's WKWebView. It communicates through a clearly defined Controller API and must not access internal Swift or mpv implementation details directly. The API is designed to preserve future transport flexibility; remote control from other devices is a possible future extension, not a committed v1 feature.

A separate Playback Interface is a proposed architectural option, not yet approved. See [Documentation/ARCHITECTURE.md](Documentation/ARCHITECTURE.md), [Documentation/CONTROLLER_API.md](Documentation/CONTROLLER_API.md), and [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md).

English is the initial UI and documentation language. Controller UI localization is designed around language-specific JSON catalogs with English as fallback; no localization implementation exists yet. See [Documentation/LOCALIZATION.md](Documentation/LOCALIZATION.md).

## Platform Roadmap

| Platform | Status |
|---|---|
| macOS 15+ (Apple Silicon) | Primary development platform |
| Linux | Planned next platform stage |
| Windows | Possible future platform |

The current development environment is macOS 15.7.7. Compatibility with newer macOS versions, including macOS 27, is a design goal.

## Project Status

ShowCue is in early development.

Currently implemented is a Swift package at `Core/` with basic marker data models, versioned JSON storage, marker collection, settings, and a forward-only playback monitor. The binding minimum marker position and distance rules, directional marker-crossing reliability, command interruption, and speed-mode behavior are not implemented.

Not implemented: native macOS application, WKWebView Controller UI, Controller API, mpv integration, rendering, localization, timeline, marker editor, themes, or import/export. See [PROJECT_HANDBOOK.md](PROJECT_HANDBOOK.md) for the detailed status.

## Development

The Swift package is in `Core/`. Verified commands, run with `Core/` as the working directory:

```bash
cd Core
swift build
swift test
```

There is no lint, format, or typecheck script configured. Do not run `swift test` from the repository root as an assumed package command.

## Open Source

ShowCue is free and open-source software under the GNU General Public License version 3 or later (GPL-3.0-or-later).

See [LICENSE](LICENSE) and [Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md](Documentation/OPEN_SOURCE_AND_DEPENDENCIES.md).

## Contributions

See [CONTRIBUTING.md](CONTRIBUTING.md).
