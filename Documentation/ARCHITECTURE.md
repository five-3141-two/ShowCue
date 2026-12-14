# ShowCue – Architecture

## Product
ShowCue is a professional slideshow-based multimedia player.

## Platform roadmap
1. macOS 15+ – Apple Silicon
2. Linux
3. Windows – optional

## Architecture principles
- Platform-independent application core
- Platform-specific user interfaces and system integrations
- Versioned JSON data formats
- Portable marker, settings and theme data
- Import/export via ZIP archive
- Backward-compatible data migrations

## Technology – initial macOS implementation
- Swift
- SwiftUI and AppKit
- libmpv for video playback
- Bundled compatible mpv and FFmpeg baseline

## Core modules
- Models
- Markers
- Settings
- Themes
- ImportExport

## macOS application
- Main video window
- Separate controller window
- Multi-monitor support
- Native macOS integration

## Future platforms
Linux and optionally Windows will implement their own
platform-specific interfaces while sharing portable data formats
and application logic wherever practical.
