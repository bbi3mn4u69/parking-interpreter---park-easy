import Foundation
import Testing
import UIKit
@testable import Park_Easy

@MainActor
struct ParkingMediaImportTests {
    @Test func `valid image import stores display data and begins review`() throws {
        let model = ParkingFlowModel(now: Date(timeIntervalSince1970: 100))
        let sourceData = try #require(testImage(size: CGSize(width: 40, height: 20)).pngData())
        let displayData = try #require(ParkingImageProcessor.displayData(from: sourceData))

        let imported = model.recogniseImage(imageData: displayData)

        #expect(imported)
        #expect(model.capturedImageData == displayData)
        #expect(model.selectedSign == .oneHourWeekday)
        #expect(model.path == [.review])
    }

    @Test func `malformed image data is rejected without changing the journey`() {
        let model = ParkingFlowModel(now: Date(timeIntervalSince1970: 100))

        let processedData = ParkingImageProcessor.displayData(from: Data([0x00, 0x01, 0x02]))
        let imported = model.recogniseImage(imageData: processedData)

        #expect(processedData == nil)
        #expect(!imported)
        #expect(model.capturedImageData == nil)
        #expect(model.selectedSign == nil)
        #expect(model.path.isEmpty)
    }

    @Test func `large image import is bounded for in-memory display`() throws {
        let sourceData = try #require(testImage(size: CGSize(width: 2400, height: 1200)).jpegData(compressionQuality: 1))
        let displayData = try #require(ParkingImageProcessor.displayData(from: sourceData, maxPixelSize: 600))
        let decodedImage = try #require(UIImage(data: displayData))

        #expect(max(decodedImage.size.width, decodedImage.size.height) <= 600)
        #expect(decodedImage.size.width / decodedImage.size.height == 2)
    }

    private func testImage(size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
