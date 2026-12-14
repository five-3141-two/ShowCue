
import Foundation

/// Saves and loads ShowCue marker documents as JSON files.
public enum MarkerDocumentStore {

    /// Saves a marker document to the specified URL.
    public static func save(
        _ document: MarkerDocument,
        to url: URL
    ) throws {

        let encoder = JSONEncoder()
        encoder.outputFormatting = [
            .prettyPrinted,
            .sortedKeys
        ]

        let data = try encoder.encode(document)

        try data.write(
            to: url,
            options: .atomic
        )
    }

    /// Loads and validates a marker document from a JSON file.
    public static func load(
        from url: URL
    ) throws -> MarkerDocument {

        let data = try Data(contentsOf: url)

        let decoder = JSONDecoder()

        return try decoder.decode(
            MarkerDocument.self,
            from: data
        )
    }
}

