# Open Source and Dependencies

Status labels follow [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md).

## Project License

**Binding Decision:** ShowCue is licensed under GNU GPL-3.0-or-later.

The source code is publicly available. Forks, modifications, and redistribution are explicitly welcome under the terms of the license.

## Dependency Policy

**Binding Decision:** ShowCue uses exclusively open-source software. All dependencies must have licenses compatible with GPL-3.0-or-later. No proprietary or non-redistributable components are permitted.

## Video Engine Direction

**Established technology direction:** mpv/libmpv together with FFmpeg is the intended playback technology.

### mpv / libmpv

- Open-source video playback engine.
- GPL-compatible build.
- Intended integration through libmpv.
- Apple Silicon support required.
- Exact integration architecture remains open.

### FFmpeg

- Open-source multimedia framework.
- GPL-compatible build.
- GPL components may be enabled where required.
- Builds using `--enable-nonfree` are prohibited.

## Distribution

- Source code of bundled components must be made available.
- Exact versions and source revisions must be documented.
- Build configurations must be reproducible.
- Required copyright and license notices must accompany distributions.
- Third-party modifications must be documented.

## Platform Strategy

Initial platform: macOS 15+ on Apple Silicon (ARM64). Future platforms: Linux and optionally Windows. Dependency choices should consider future cross-platform support.

## Updates

Bundled components must be versioned and compatibility-tested before distribution. Updates must not silently introduce incompatible licenses or proprietary dependencies.

## Localization and Web UI Tooling

**Technical Proposal:** JSON translation catalogs and built-in browser internationalization/formatting APIs introduce no third-party dependency. Any future TypeScript build tooling, bundler, localization library, or other web dependency requires the same license and dependency review as all other components. No such tooling or dependency is currently selected or approved.
