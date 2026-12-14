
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
