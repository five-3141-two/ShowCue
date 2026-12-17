# Open Source and Dependencies

## Project license

ShowCue is licensed under GNU GPL-3.0-or-later.

The source code is publicly available. Forks, modifications and
redistribution are explicitly welcome under the terms of the license.

## Dependency policy

ShowCue uses exclusively open-source software.

All dependencies must have licenses compatible with GPL-3.0-or-later.

No proprietary or non-redistributable components are permitted.

## Video engine

### mpv / libmpv

- Open-source video playback engine.
- GPL-compatible build.
- Embedded through the libmpv API.
- Apple Silicon support required.

### FFmpeg

- Open-source multimedia framework.
- GPL-compatible build.
- GPL components may be enabled where required.
- Builds using --enable-nonfree are prohibited.

## Distribution

- Source code of bundled components must be made available.
- Exact versions and source revisions must be documented.
- Build configurations must be reproducible.
- Required copyright and license notices must accompany distributions.
- Third-party modifications must be documented.

## Platform strategy

Initial platform:
- macOS 15+
- Apple Silicon (ARM64)

Future platforms:
- Linux
- Windows (optional)

Dependency choices should consider future cross-platform support.

## Updates

Bundled components must be versioned and compatibility-tested before
distribution.

Updates must not silently introduce incompatible licenses or
proprietary dependencies.
