
# ShowCue – Marker Data Format

## 1. Purpose

This document defines the JSON format used by ShowCue
to store video markers.

Each marker document belongs to one specific video file.

## 2. File format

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

## 4. Document fields

| Field | Type | Description |
|---|---|---|
| format | String | Format identifier |
| version | Integer | Data format version |
| video | Object | Associated video |
| markers | Array | List of markers |

## 5. Video reference

| Field | Type | Description |
|---|---|---|
| filename | String | Video filename |
| path | String | Full video file path |

The full path is currently used to distinguish video files
with identical filenames in different directories.

Paths are platform-dependent. Cross-platform import and
export rules will be defined separately in a future version.

## 6. Marker fields

| Field | Type | Description |
|---|---|---|
| id | UUID | Unique marker identifier |
| timeMilliseconds | Integer | Authoritative marker position |
| timeText | String | Human-readable time |
| name | String? | Optional marker name |
| description | String? | Optional marker description |

## 7. Time representation

The authoritative time value is stored as integer milliseconds.

The human-readable representation uses:

`hh:mm:ss,mmm`

Examples:

- `00:00:01,250`
- `00:02:05,500`
- `01:15:30,000`
- `100:00:00,000`

The hour component may exceed two digits.

`timeText` is generated from `timeMilliseconds`.
It is never treated as an independent source of truth.

## 8. Validation

When loading a marker document:

- The format identifier must be `ShowCueMarkers`.
- The version must be supported.
- Marker times must not be negative.
- Marker UUIDs identify individual markers.

Unsupported formats and versions are rejected.

## 9. Future extensions

The following topics are intentionally deferred:

- Cross-platform path handling
- Import and export compatibility
- Video file identification beyond filename and path
- Format migrations
- Import conflict resolution
- Backup and recovery
- Additional video metadata

## 10. Compatibility

The format is designed to be platform-independent wherever
possible.

The JSON structure must remain usable by future ShowCue
implementations for Linux and Windows.
