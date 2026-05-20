import Foundation

struct PhotoItem: Identifiable, Hashable, Codable {
    let id: String
    var imageData: Data?
    var imageURL: String?
    var storagePath: String?
    var contentType: String?
    var placeholderIndex: Int

    init(
        id: String = UUID().uuidString,
        imageData: Data? = nil,
        imageURL: String? = nil,
        storagePath: String? = nil,
        contentType: String? = nil,
        placeholderIndex: Int
    ) {
        self.id = id
        self.imageData = imageData
        self.imageURL = imageURL
        self.storagePath = storagePath
        self.contentType = contentType
        self.placeholderIndex = placeholderIndex
    }

    enum CodingKeys: String, CodingKey {
        case id
        case imageData
        case imageURL
        case storagePath
        case contentType
        case placeholderIndex
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        imageData = try container.decodeIfPresent(Data.self, forKey: .imageData)
        imageURL = try container.decodeIfPresent(String.self, forKey: .imageURL)
        storagePath = try container.decodeIfPresent(String.self, forKey: .storagePath)
        contentType = try container.decodeIfPresent(String.self, forKey: .contentType)
        placeholderIndex = try container.decodeIfPresent(Int.self, forKey: .placeholderIndex) ?? 0
    }

    static func mock(index: Int) -> PhotoItem {
        PhotoItem(placeholderIndex: index)
    }
}
