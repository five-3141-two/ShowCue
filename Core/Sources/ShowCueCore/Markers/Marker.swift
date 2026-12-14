

import Foundation

/// A single playback marker in a video.
public struct Marker: Identifiable, Codable, Equatable, Sendable {

    public let id: UUID
    public var timeMilliseconds: Int64
    public var name: String?
    public var description: String?

    /// Human-readable time in the format hh:mm:ss,mmm.
    /// Always derived from timeMilliseconds.
    public var timeText: String {
        let milliseconds = max(0, timeMilliseconds)

        let hours = milliseconds / 3_600_000
        let minutes = (milliseconds / 60_000) % 60
        let seconds = (milliseconds / 1_000) % 60
        let millis = milliseconds % 1_000

        return String(
            format: "%02lld:%02lld:%02lld,%03lld",
            hours,
            minutes,
            seconds,
            millis
        )
    }

    public init(
        id: UUID = UUID(),
        timeMilliseconds: Int64,
        name: String? = nil,
        description: String? = nil
    ) {
        self.id = id
        self.timeMilliseconds = max(0, timeMilliseconds)
        self.name = name
        self.description = description
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case timeMilliseconds
        case timeText
        case name
        case description
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        timeMilliseconds = try container.decode(
            Int64.self,
            forKey: .timeMilliseconds
        )

        guard timeMilliseconds >= 0 else {
            throw DecodingError.dataCorruptedError(
                forKey: .timeMilliseconds,
                in: container,
                debugDescription: "Marker time cannot be negative."
            )
        }

        name = try container.decodeIfPresent(String.self, forKey: .name)
        description = try container.decodeIfPresent(
            String.self,
            forKey: .description
        )

        // timeText is intentionally not decoded.
        // It is always regenerated from timeMilliseconds.
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encode(timeMilliseconds, forKey: .timeMilliseconds)
        try container.encode(timeText, forKey: .timeText)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encodeIfPresent(description, forKey: .description)
    }
}
