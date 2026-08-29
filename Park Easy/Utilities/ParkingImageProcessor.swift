import ImageIO
import UIKit

nonisolated enum ParkingImageProcessor {
    static func displayData(from data: Data, maxPixelSize: CGFloat = 1_600) -> Data? {
        guard !data.isEmpty,
              maxPixelSize > 0,
              let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]

        guard let image = CGImageSourceCreateThumbnailAtIndex(
            source,
            0,
            options as CFDictionary
        ) else {
            return nil
        }

        return UIImage(cgImage: image).jpegData(compressionQuality: 0.86)
    }
}
