# ShowCue — mpv/libmpv Backward-Playback Feasibility

**Status:** Technical Feasibility Finding based on upstream documentation review. No ShowCue-specific playback test has been performed.

Status labels follow [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md).

## Established Technology Direction

**Binding Decision (established technology direction):** mpv/libmpv together with FFmpeg is the intended playback technology for ShowCue. This document does not reopen playback-engine selection.

The precise integration architecture and technical feasibility of individual playback capabilities remain subject to implementation and testing. A separately named Playback Interface is not an approved architecture component.

## Current Implementation

**Current Implementation:** ShowCue has no mpv/libmpv integration, playback test harness, reverse-playback test, or application target. No empirical ShowCue feasibility test has been performed.

## Upstream Sources Reviewed

Sources were reviewed on 29 December 2026. Line references are to the official v0.42.0 source snapshot.

| Source | Revision / date | Link |
|---|---|---|
| Official mpv manual | Master documentation, reviewed 29 December 2026 | <https://mpv.io/manual/master/> |
| `DOCS/man/options.rst` — `--speed` | Release `v0.42.0`, published 5 November 2026; commit `b0841e8c4d156b8403dc1876c4cbd9011eb583f3`, lines 262–267 | [Source](https://github.com/mpv-player/mpv/blob/b0841e8c4d156b8403dc1876c4cbd9011eb583f3/DOCS/man/options.rst#L262-L267) |
| `DOCS/man/options.rst` — `--play-direction` | Same revision, lines 572–722 | [Source](https://github.com/mpv-player/mpv/blob/b0841e8c4d156b8403dc1876c4cbd9011eb583f3/DOCS/man/options.rst#L572-L722) |
| Backward reversal buffers and overlap settings | Same revision, lines 723–769 | [Reversal buffers](https://github.com/mpv-player/mpv/blob/b0841e8c4d156b8403dc1876c4cbd9011eb583f3/DOCS/man/options.rst#L723-L750), [overlap settings](https://github.com/mpv-player/mpv/blob/b0841e8c4d156b8403dc1876c4cbd9011eb583f3/DOCS/man/options.rst#L751-L769) |
| Backward batch and demuxer step settings | Same revision, lines 770–793 | [Batch](https://github.com/mpv-player/mpv/blob/b0841e8c4d156b8403dc1876c4cbd9011eb583f3/DOCS/man/options.rst#L770-L784), [demuxer step](https://github.com/mpv-player/mpv/blob/b0841e8c4d156b8403dc1876c4cbd9011eb583f3/DOCS/man/options.rst#L785-L793) |
| Official release | `v0.42.0`, 5 November 2026 | <https://github.com/mpv-player/mpv/releases/tag/v0.42.0> |
| Official master snapshot checked for consistency | Commit `79b60256433fa170eef34523b9eab89fa81b2802`, 28 December 2026 | [options.rst](https://github.com/mpv-player/mpv/blob/79b60256433fa170eef34523b9eab89fa81b2802/DOCS/man/options.rst) |

## Documented Upstream Limitations — Technical Feasibility Finding

The official mpv documentation states:

- `--play-direction=backward` attempts reverse playback with decreasing media time. Changing direction during playback issues a high-resolution seek.
- Backward playback is described as “extremely fragile,” potentially much slower than forward playback, dependent on the file being played, and capable of breaking other features.
- Backward playback is not a first-class feature. The manual describes implementation trade-offs that disrupt normal pipelining.
- Backward demuxing relies on the demuxer cache; cache size affects behavior and can cause excessive seeking or resource problems.
- Backward decoding is emulated: libavcodec does not decode backward natively, so data is decoded forward in chunks, buffered, and returned in reverse. This may require large buffers.
- Documented problems include incorrect behavior or artifacts, stalls, high CPU usage, poor performance, unsupported codecs/containers that are not reliably detected, difficulties with hardware decoding, relative-seek oddities, and audio artifacts.
- The manual recommends tuning the demuxer cache, reversal buffers, backward overlap/batch, and backward step. It advises disabling hardware decoding and unnecessary filters for backward playback.
- `--speed` is documented separately as a speed factor. The manual does not guarantee that a requested reverse speed is achieved in real time.

These are statements about mpv/libmpv in general, not verified ShowCue results.

## ShowCue Conclusions — Technical Feasibility Finding

- Continuous reverse playback at the required speeds is unproven for ShowCue.
- Upstream documentation indicates significant reliability, compatibility, resource, and audio risks.
- Absence of an empirical ShowCue test prevents claims about speed accuracy, position-update cadence, marker-crossing reliability, corrective seek/pause accuracy, or cancellation behavior.
- This does not change Binding Product Intent: continuous backward playback at 1x, if implemented, is normal playback with symmetric marker handling; marker-aware Fast Backward at 2x/4x/8x is intended subject to feasibility.
- Direct backward marker navigation remains mandatory regardless of continuous reverse-playback feasibility.

## Proposed Follow-Up Spike — Technical Proposal

Before committing to continuous backward playback, perform a focused proof-of-concept covering:

1. Supported reverse speeds and whether requested speeds match achieved throughput.
2. Real-time reliability across representative target files.
3. Media, container, codec, and hardware-decoding compatibility.
4. Position-report latency, update granularity, and directional marker-crossing reliability.
5. Corrective seek and pause accuracy when a marker has already been passed.
6. Memory, CPU, GPU, caching, and buffering costs.
7. Interruption and cancellation behavior under delayed asynchronous confirmations.
8. Audio behavior, including artifacts, timing, or muting implications.

No implementation or spike has been performed.

## Open Decisions

- Whether continuous backward playback at 1x and marker-aware Fast Backward at 2x/4x/8x are feasible and should be implemented.
- Playback integration architecture and adapter placement.
- Handling when marker-aware Fast Backward hits media start without another marker.
- User-visible fallback if reverse modes are deferred.
- Audio policy during reverse playback.
