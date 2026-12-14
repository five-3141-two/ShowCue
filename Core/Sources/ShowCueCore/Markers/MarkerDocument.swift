
import Foundation

/// Identifies the video associated with a marker document.
public struct MarkerVideoReference: Codable, Equatable, Sendable {

    public var filename: String
    public var path: String

    public init(filename: String, path: String) {
        self.filename = filename
        self.path = path
    }
}

/// A complete marker document belonging to one video.
public struct MarkerDocument: Codable, Equatable, Sendable {
    
    public static let currentFormat = "ShowCueMarkers"
    public static let currentVersion = 1
    
    public let format: String
    public let version: Int
    
    public var video: MarkerVideoReference
    public var markers: [Marker]
    
    public init(
        video: MarkerVideoReference,
        markers: [Marker] = []
    ) {
        self.format = Self.currentFormat
        self.version = Self.currentVersion
        self.video = video
        self.markers = markers
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        let decodedFormat = try container.decode(
            String.self,
            forKey: .format
        )
        let decodedVersion = try container.decode(
            Int.self,
            forKey: .version
        )
        
        guard decodedFormat == Self.currentFormat else {
            throw DecodingError.dataCorruptedError(
                forKey: .format,
                in: container,
                debugDescription: "Unsupported marker document format."
            )
        }
        
        guard decodedVersion == Self.currentVersion else {
            throw DecodingError.dataCorruptedError(
                forKey: .version,
                in: container,
                debugDescription: "Unsupported marker document version."
            )
        }
        
        format = decodedFormat
        version = decodedVersion
        video = try container.decode(
            MarkerVideoReference.self,
            forKey: .video
        )
        markers = try container.decode(
            [Marker].self,
            forKey: .markers
        )
    }
    
    private enum CodingKeys: String, CodingKey {
        case format
        case version
        case video
        case markers
    }
}

