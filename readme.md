# ShowCue

**Professional Slideshow-Based Multimedia Player**

ShowCue is an open-source multimedia player designed for professional slideshow presentations and video-based shows.

## Project goals

- Minimalist video playback window
- Separate, configurable playback controller
- Precise marker management and navigation
- Automatic playback pause at configured markers
- Thumbnail-based timeline
- Multi-monitor support
- Customizable controls, themes and status indicators
- Portable settings, markers and themes
- Cross-platform architecture

## Platform roadmap

| Platform | Status |
|---|---|
| macOS 15+ (Apple Silicon) | Primary development platform |
| Linux | Planned |
| Windows | Possible future platform |

The current development environment is macOS 15.7.7. Compatibility with macOS 26 and later releases is a design goal.

## Technology

- Swift
- SwiftUI and AppKit
- mpv / libmpv
- FFmpeg
- Versioned JSON data formats

## Architecture

ShowCue is designed around a platform-independent application core.

Platform-specific user interfaces and system integrations are kept separate wherever practical.

## Open Source

ShowCue is free and open-source software.

The project is licensed under the GNU General Public License version 3 or later (GPL-3.0-or-later).

Contributions, modifications and forks are welcome under the terms of the license.

All third-party dependencies and bundled components must have licenses compatible with the project's distribution model.

See [LICENSE](LICENSE) for the complete license text.

## Development

The primary development platform is macOS with Apple Silicon.

The platform-independent core is maintained as a Swift Package in the `Core` directory.

Build and test the core:

```bash
cd Core
swift build
swift test
```

## Project status

ShowCue is currently in early development.

Interfaces, data formats and implementation details may evolve.

## Contributions

Contribution guidelines will be added before the first public release.
