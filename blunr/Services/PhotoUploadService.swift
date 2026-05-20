import Foundation
import UIKit

protocol PhotoUploadServicing {
    func makePhotoItem(from data: Data?, count: Int) -> PhotoItem
}

struct MockPhotoUploadService: PhotoUploadServicing {
    func makePhotoItem(from data: Data?, count: Int) -> PhotoItem {
        PhotoItem(
            imageData: normalizedImageData(from: data),
            contentType: "image/jpeg",
            placeholderIndex: count
        )
    }

    private func normalizedImageData(from data: Data?) -> Data? {
        guard let data, let image = UIImage(data: data) else { return data }
        let maxDimension: CGFloat = 1600
        let aspectWidth = maxDimension / max(image.size.width, 1)
        let aspectHeight = maxDimension / max(image.size.height, 1)
        let scale = min(1, aspectWidth, aspectHeight)
        let targetSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let rendered = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return rendered.jpegData(compressionQuality: 0.8) ?? data
    }
}
