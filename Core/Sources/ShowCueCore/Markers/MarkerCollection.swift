
import Foundation

/// Manages the markers associated with a video.
public struct MarkerCollection: Sendable {

    private(set) public var markers: [Marker]

    public init(markers: [Marker] = []) {
        self.markers = markers.sorted {
            if $0.timeMilliseconds == $1.timeMilliseconds {
                return $0.id.uuidString < $1.id.uuidString
            }

            return $0.timeMilliseconds < $1.timeMilliseconds
        }
    }

    /// Adds a marker and keeps the collection chronologically sorted.
    public mutating func add(_ marker: Marker) {
        guard !markers.contains(where: { $0.id == marker.id }) else {
            return
        }

        markers.append(marker)
        sort()
    }

    /// Removes a marker by its unique identifier.
    @discardableResult
    public mutating func remove(id: UUID) -> Marker? {
        guard let index = markers.firstIndex(where: { $0.id == id }) else {
            return nil
        }

        return markers.remove(at: index)
    }

    /// Returns the first marker strictly after the given position.
    public func nextMarker(
        after timeMilliseconds: Int64
    ) -> Marker? {
        markers.first {
            $0.timeMilliseconds > timeMilliseconds
        }
    }

    /// Returns the last marker strictly before the given position.
    public func previousMarker(
        before timeMilliseconds: Int64
    ) -> Marker? {
        markers.last {
            $0.timeMilliseconds < timeMilliseconds
        }
    }

    /// Replaces an existing marker with updated data.
    @discardableResult
    public mutating func update(_ marker: Marker) -> Bool {
        guard let index = markers.firstIndex(
            where: { $0.id == marker.id }
        ) else {
            return false
        }

        markers[index] = marker
        sort()
        return true
    }

    /// Moves an existing marker to a new time position.
    @discardableResult
    public mutating func move(
        id: UUID,
        to timeMilliseconds: Int64
    ) -> Bool {
        guard let index = markers.firstIndex(
            where: { $0.id == id }
        ) else {
            return false
        }

        markers[index].timeMilliseconds = max(0, timeMilliseconds)
        sort()
        return true
    }

    private mutating func sort() {
        markers.sort {
            if $0.timeMilliseconds == $1.timeMilliseconds {
                return $0.id.uuidString < $1.id.uuidString
            }

            return $0.timeMilliseconds < $1.timeMilliseconds
        }
    }
}

