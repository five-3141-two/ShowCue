/// The current playback mode relevant to marker detection.
public enum MarkerPlaybackMode: Sendable {
    case normal
    case fastForward
    case fastBackward
}

/// Controls whether markers are considered while fast seeking.
public struct MarkerPlaybackSettings: Equatable, Sendable {

    /// Consider markers during fast forward.
    /// Disabled by default.
    public var considerMarkersDuringFastForward: Bool

    /// Consider markers during fast backward.
    /// Disabled by default.
    public var considerMarkersDuringFastBackward: Bool

    public init(
        considerMarkersDuringFastForward: Bool = false,
        considerMarkersDuringFastBackward: Bool = false
    ) {
        self.considerMarkersDuringFastForward =
            considerMarkersDuringFastForward

        self.considerMarkersDuringFastBackward =
            considerMarkersDuringFastBackward
    }
}
