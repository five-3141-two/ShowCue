
import Foundation
import Testing
@testable import ShowCueCore

@Test
func testMarkerTimeFormatting() {
    let marker = Marker(timeMilliseconds: 125_500)

    #expect(marker.timeText == "00:02:05,500")
}

@Test
func testMarkerTimeFormattingWithLongDuration() {
    let marker = Marker(timeMilliseconds: 360_000_000)

    #expect(marker.timeText == "100:00:00,000")
}

@Test
func testMarkerDocumentJSONRoundTrip() throws {
    let marker = Marker(
        timeMilliseconds: 125_500,
        name: "Szene 2",
        description: "Beginn der zweiten Präsentationssequenz"
    )

    let document = MarkerDocument(
        video: MarkerVideoReference(
            filename: "presentation.mp4",
            path: "/Users/spr/Movies/Show/presentation.mp4"
        ),
        markers: [marker]
    )

    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    let json = try encoder.encode(document)
    let decoded = try JSONDecoder().decode(
        MarkerDocument.self,
        from: json
    )

    #expect(decoded == document)
    #expect(decoded.markers[0].timeText == "00:02:05,500")
    #expect(decoded.video.filename == "presentation.mp4")
    #expect(
        decoded.video.path ==
        "/Users/spr/Movies/Show/presentation.mp4"
    )
}

@Test
func testMarkerTimeTextIsRegeneratedWhenDecoding() throws {
    let json = """
    {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "timeMilliseconds": 125500,
        "timeText": "99:99:99,999"
    }
    """

    let marker = try JSONDecoder().decode(
        Marker.self,
        from: Data(json.utf8)
    )

    #expect(marker.timeText == "00:02:05,500")
}


@Test
func testMarkerDocumentRejectsUnknownFormat() throws {
    let json = """
    {
        "format": "UnknownFormat",
        "version": 1,
        "video": {
            "filename": "test.mp4",
            "path": "/Videos/test.mp4"
        },
        "markers": []
    }
    """

    #expect(throws: (any Error).self) {
        try JSONDecoder().decode(
            MarkerDocument.self,
            from: Data(json.utf8)
        )
    }
}

@Test
func testMarkerDocumentRejectsUnknownVersion() throws {
    let json = """
    {
        "format": "ShowCueMarkers",
        "version": 99,
        "video": {
            "filename": "test.mp4",
            "path": "/Videos/test.mp4"
        },
        "markers": []
    }
    """

    #expect(throws: (any Error).self) {
        try JSONDecoder().decode(
            MarkerDocument.self,
            from: Data(json.utf8)
        )
    }
}


@Test
func testMarkerDocumentStoreSaveAndLoad() throws {
    let marker = Marker(
        timeMilliseconds: 125_500,
        name: "Szene 2",
        description: "Beginn der zweiten Präsentationssequenz"
    )

    let document = MarkerDocument(
        video: MarkerVideoReference(
            filename: "presentation.mp4",
            path: "/Users/spr/Movies/Show/presentation.mp4"
        ),
        markers: [marker]
    )

    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)

    try FileManager.default.createDirectory(
        at: directory,
        withIntermediateDirectories: true
    )

    defer {
        try? FileManager.default.removeItem(at: directory)
    }

    let fileURL = directory.appendingPathComponent("markers.json")

    try MarkerDocumentStore.save(document, to: fileURL)

    #expect(FileManager.default.fileExists(atPath: fileURL.path))

    let loadedDocument = try MarkerDocumentStore.load(from: fileURL)

    #expect(loadedDocument == document)
    #expect(loadedDocument.markers[0].timeText == "00:02:05,500")
}


@Test
func testMarkerCollectionSortsMarkers() {
    let first = Marker(timeMilliseconds: 1_000)
    let second = Marker(timeMilliseconds: 3_000)
    let third = Marker(timeMilliseconds: 2_000)

    let collection = MarkerCollection(
        markers: [first, second, third]
    )

    #expect(collection.markers.map(\.timeMilliseconds) == [
        1_000, 2_000, 3_000
    ])
}

@Test
func testMarkerCollectionAddsMarkers() {
    var collection = MarkerCollection()

    let marker = Marker(timeMilliseconds: 2_000)
    collection.add(marker)

    #expect(collection.markers.count == 1)
    #expect(collection.markers.first?.id == marker.id)
}

@Test
func testMarkerCollectionPreventsDuplicateIDs() {
    var collection = MarkerCollection()

    let markerID = UUID()
    let first = Marker(id: markerID, timeMilliseconds: 1_000)
    let duplicate = Marker(id: markerID, timeMilliseconds: 2_000)

    collection.add(first)
    collection.add(duplicate)

    #expect(collection.markers.count == 1)
    #expect(collection.markers[0].timeMilliseconds == 1_000)
}

@Test
func testMarkerCollectionRemovesAndNavigates() {
    let first = Marker(timeMilliseconds: 1_000)
    let second = Marker(timeMilliseconds: 2_000)
    let third = Marker(timeMilliseconds: 3_000)

    var collection = MarkerCollection(
        markers: [first, second, third]
    )

    #expect(collection.nextMarker(after: 1_000)?.id == second.id)
    #expect(collection.previousMarker(before: 3_000)?.id == second.id)

    let removed = collection.remove(id: second.id)

    #expect(removed?.id == second.id)
    #expect(collection.markers.count == 2)
    #expect(collection.nextMarker(after: 1_000)?.id == third.id)
}


@Test
func testMarkerCollectionUpdatesMarker() {
    let marker = Marker(
        timeMilliseconds: 1_000,
        name: "Alte Szene"
    )

    var collection = MarkerCollection(markers: [marker])

    let updatedMarker = Marker(
        id: marker.id,
        timeMilliseconds: 2_000,
        name: "Neue Szene",
        description: "Aktualisierte Beschreibung"
    )

    let success = collection.update(updatedMarker)

    #expect(success)
    #expect(collection.markers.count == 1)
    #expect(collection.markers[0].id == marker.id)
    #expect(collection.markers[0].timeMilliseconds == 2_000)
    #expect(collection.markers[0].name == "Neue Szene")
    #expect(
        collection.markers[0].description ==
        "Aktualisierte Beschreibung"
    )
}

@Test
func testMarkerCollectionMovesMarkerAndResorts() {
    let first = Marker(timeMilliseconds: 1_000)
    let second = Marker(timeMilliseconds: 2_000)
    let third = Marker(timeMilliseconds: 3_000)

    var collection = MarkerCollection(
        markers: [first, second, third]
    )

    let success = collection.move(
        id: third.id,
        to: 500
    )

    #expect(success)
    #expect(collection.markers.map(\.timeMilliseconds) == [
        500, 1_000, 2_000
    ])
    #expect(collection.markers[0].id == third.id)
}

@Test
func testPlaybackMonitorDetectsLateMarkerPosition() {
    let marker = Marker(timeMilliseconds: 5_500)
    var monitor = MarkerPlaybackMonitor(
        initialPositionMilliseconds: 5_499
    )

    let action = monitor.update(
        positionMilliseconds: 5_501,
        markers: [marker]
    )

    #expect(action == .seek(toMilliseconds: 5_500))
    #expect(monitor.phase == .seekingToMarker)
}

@Test
func testPlaybackMonitorWaitsForSeekBeforePausing() {
    let marker = Marker(timeMilliseconds: 5_500)
    var monitor = MarkerPlaybackMonitor(
        initialPositionMilliseconds: 5_000
    )

    let action = monitor.update(
        positionMilliseconds: 6_000,
        markers: [marker]
    )

    #expect(action == .seek(toMilliseconds: 5_500))

    let pauseAction = monitor.seekDidComplete()

    #expect(pauseAction == .pause)
    #expect(monitor.phase == .pausingAtMarker)
}

@Test
func testPlaybackMonitorIgnoresUpdatesDuringMarkerPause() {
    let first = Marker(timeMilliseconds: 5_500)
    let second = Marker(timeMilliseconds: 5_800)

    var monitor = MarkerPlaybackMonitor(
        initialPositionMilliseconds: 5_000
    )

    _ = monitor.update(
        positionMilliseconds: 6_000,
        markers: [first, second]
    )

    // A delayed position update must not trigger another marker.
    let action = monitor.update(
        positionMilliseconds: 6_500,
        markers: [first, second]
    )

    #expect(action == nil)

    _ = monitor.seekDidComplete()

    let anotherAction = monitor.update(
        positionMilliseconds: 6_700,
        markers: [first, second]
    )

    #expect(anotherAction == nil)
    #expect(monitor.phase == .pausingAtMarker)
}

@Test
func testPlaybackMonitorResumesAfterMarkerPause() {
    let first = Marker(timeMilliseconds: 5_500)
    let second = Marker(timeMilliseconds: 6_000)

    var monitor = MarkerPlaybackMonitor(
        initialPositionMilliseconds: 5_000
    )

    _ = monitor.update(
        positionMilliseconds: 5_700,
        markers: [first, second]
    )

    _ = monitor.seekDidComplete()
    monitor.pauseDidComplete()

    #expect(monitor.phase == .pausedAtMarker)

    monitor.resume()

    #expect(monitor.phase == .monitoring)

    let action = monitor.update(
        positionMilliseconds: 6_100,
        markers: [first, second]
    )

    #expect(action == .seek(toMilliseconds: 6_000))
}
