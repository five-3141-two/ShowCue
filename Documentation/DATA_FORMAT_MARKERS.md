# ShowCue — Marker Data Format

Status labels follow [PROJECT_HANDBOOK.md](../PROJECT_HANDBOOK.md).

## 1. Purpose

This document defines the JSON format used by ShowCue to store video markers.

Each marker document belongs to one specific video file.

## 2. File Format

- Format identifier: `ShowCueMarkers`
- Current version: `1`
- File extension: `.json`
- Encoding: UTF-8
- Structure: JSON

## 3. Example

```json
{
  "format": "ShowCueMarkers",
  "version": 1,
  "video": {
    "filename": "presentation.mp4",
    "path": "/Users/spr/Movies/Show/presentation.mp4"
  },
  "markers": [
    {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "timeMilliseconds": 125500,
      "timeText": "00:02:05,500",
      "name": "Scene 2",
      "description": "Beginning of the second presentation sequence"
    }
  ]
}
```

## 4. Document Fields

| Field | Type | Description |
|---|---|---|
| format | String | Format identifier |
| version | Integer | Data format version |
| video | Object | Associated video |
| markers | Array | List of markers |

## 5. Video Reference

| Field | Type | Description |
|---|---|---|
| filename | String | Video filename |
| path | String | Full video file path |

The full path is currently used to distinguish video files with identical filenames in different directories.

Paths are platform-dependent. Cross-platform import and export rules will be defined separately in a future version.

## 6. Marker Fields

| Field | Type | Description |
|---|---|---|
| id | UUID | Unique marker identifier |
| timeMilliseconds | Integer | Authoritative marker position |
| timeText | String | Human-readable time |
| name | String? | Optional marker name |
| description | String? | Optional marker description |

## 7. Time Representation

The authoritative time value is stored as integer milliseconds.

The human-readable representation uses `hh:mm:ss,mmm`:

- `00:00:01,250`
- `00:02:05,500`
- `01:15:30,000`
- `100:00:00,000`

The hour component may exceed two digits.

`timeText` is generated from `timeMilliseconds`. It is never treated as an independent source of truth.

## 8. Validation

### Current Implementation

When loading a marker document, current code checks that:

- The format identifier is `ShowCueMarkers`.
- The version is supported (currently version 1).
- `timeMilliseconds` is not negative.
- Marker UUIDs identify individual markers.

Unsupported formats and versions are rejected.

Current code does **not** enforce the binding marker constraints listed below. It accepts markers at zero, markers below `1,000 ms`, markers closer than `500 ms`, and equal timestamps. `MarkerCollection` currently orders equal timestamps deterministically by UUID.

### Binding Validation for New or Modified Marker Data

**Binding Decision:** Core must enforce the following for newly created or modified marker data:

- Playback starts at `0 ms`; markers at `0 ms` are not permitted.
- The earliest permitted marker position is `1,000 ms`.
- The minimum distance between markers is `500 ms`.
- Both values may be configured upward but never below those minimums.
- Equal timestamps are excluded from valid new or modified marker data.
- New markers violating minimum distance are corrected automatically where a valid position exists.
- Existing markers are never silently moved as a side effect of creating a new marker.
- If no valid position exists, marker creation is rejected with a meaningful reason.

This section describes binding requirements, not currently implemented behavior.

### Legacy Documents — Open Decision

The handling of existing or legacy marker documents that violate the constraints is **Open Decision**. No automatic migration, correction, rejection, deletion, rewriting, or silent modification of existing markers is assumed or approved.

Whether legacy handling requires a new format version is also **Open Decision**.

The exact deterministic auto-correction algorithm and tie-breaking for new markers are **Open Decision**.

## 9. Future Extensions

The following remain planned or open:

- Cross-platform path handling
- Import and export compatibility
- Video file identification beyond filename and path
- Format migrations and legacy-document handling
- Import conflict resolution
- Backup and recovery
- Additional video metadata

## 10. Compatibility

The format is designed to be platform-independent wherever possible. The JSON structure must remain usable by future ShowCue implementations for Linux and Windows.
