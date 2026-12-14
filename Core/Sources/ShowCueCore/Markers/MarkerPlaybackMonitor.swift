
/// Actions requested by the marker playback monitor.
public enum MarkerPlaybackAction: Equatable, Sendable {
    case seek(toMilliseconds: Int64)
    case pause
}

/// Public playback phases.
public enum MarkerPlaybackPhase: Equatable, Sendable {
    case monitoring
    case seekingToMarker
    case pausingAtMarker
    case pausedAtMarker
}

/// Detects crossed markers and coordinates seeking and pausing.
public struct MarkerPlaybackMonitor: Sendable {

    private enum State: Sendable {
        case monitoring
        case seeking(Marker)
        case pausing(Marker)
        case paused(Marker)
    }

    private var state: State = .monitoring
    private var lastPositionMilliseconds: Int64

    public init(initialPositionMilliseconds: Int64 = 0) {
        lastPositionMilliseconds = max(0, initialPositionMilliseconds)
    }

    public var phase: MarkerPlaybackPhase {
        switch state {
        case .monitoring:
            return .monitoring
        case .seeking:
            return .seekingToMarker
        case .pausing:
            return .pausingAtMarker
        case .paused:
            return .pausedAtMarker
        }
    }

    /// Checks whether playback has crossed a marker.
    /// Returns a seek action for the first crossed marker.
    public mutating func update(
        positionMilliseconds: Int64,
        markers: [Marker]
    ) -> MarkerPlaybackAction? {

        guard case .monitoring = state else {
            return nil
        }

        let currentPosition = max(0, positionMilliseconds)
        let previousPosition = lastPositionMilliseconds

        guard currentPosition > previousPosition else {
            return nil
        }

        lastPositionMilliseconds = currentPosition

        guard let marker = markers
            .filter({
                $0.timeMilliseconds > previousPosition &&
                $0.timeMilliseconds <= currentPosition
            })
            .min(by: {
                $0.timeMilliseconds < $1.timeMilliseconds
            }) else {
            return nil
        }

        state = .seeking(marker)

        return .seek(toMilliseconds: marker.timeMilliseconds)
    }

    /// Call when mpv confirms that the seek has completed.
    /// Only then is the pause requested.
    public mutating func seekDidComplete() -> MarkerPlaybackAction? {
        guard case .seeking(let marker) = state else {
            return nil
        }

        state = .pausing(marker)
        return .pause
    }

    /// Call when mpv confirms that playback is paused.
    public mutating func pauseDidComplete() {
        guard case .pausing(let marker) = state else {
            return
        }

        lastPositionMilliseconds = marker.timeMilliseconds
        state = .paused(marker)
    }

    /// Call when playback resumes after a marker pause.
    public mutating func resume() {
        guard case .paused(let marker) = state else {
            return
        }

        lastPositionMilliseconds = marker.timeMilliseconds
        state = .monitoring
    }

    /// Resets the monitor after an external seek or repositioning.
    public mutating func reset(to positionMilliseconds: Int64) {
        lastPositionMilliseconds = max(0, positionMilliseconds)
        state = .monitoring
    }
}

