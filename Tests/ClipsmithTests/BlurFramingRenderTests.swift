import AVFoundation
import AppKit
import XCTest
@testable import Clipsmith

final class BlurFramingRenderTests: XCTestCase {
    private var directory = URL(fileURLWithPath: NSTemporaryDirectory())

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: directory)
    }

    func testBlurFillsTheBarsOfALandscapeVideoWithoutAnyOtherEffect() async throws {
        var clip = Clip(
            sourceURL: try await makeLandscapeVideo(), mediaKind: .video, startInSeconds: 0,
            sourceStartInSeconds: 0, sourceEndInSeconds: 1, sourceDurationInSeconds: 1)
        clip.fitMode = .blur
        var track = Track(role: .main)
        track.clips = [clip]
        let built = try await CompositionBuilder().build(
            from: Project(name: "Blur", tracks: [track]),
            renderSize: CGSize(width: 180, height: 320), framesPerSecond: 30)

        let generator = AVAssetImageGenerator(asset: built.composition)
        generator.videoComposition = built.videoComposition
        let frame = try await generator.image(at: 0.5.cmTime).image

        XCTAssertGreaterThan(try redness(of: frame, atRow: 10), 150)
    }

    private func makeLandscapeVideo() async throws -> URL {
        let image = NSImage(size: NSSize(width: 320, height: 180))
        image.lockFocus()
        NSColor.red.setFill()
        NSRect(x: 0, y: 0, width: 320, height: 180).fill()
        image.unlockFocus()
        let data = try XCTUnwrap(
            NSBitmapImageRep(data: try XCTUnwrap(image.tiffRepresentation))?.representation(
                using: .png, properties: [:]))
        let png = directory.appendingPathComponent("red.png")
        try data.write(to: png)
        return try await StillImageVideoWriter(directory: directory).makeVideo(
            from: png, size: CGSize(width: 320, height: 180), mode: .fit)
    }

    private func redness(of image: CGImage, atRow row: Int) throws -> Int {
        let strip = try XCTUnwrap(
            image.cropping(to: CGRect(x: image.width / 2, y: row, width: 1, height: 1)))
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try XCTUnwrap(
            CGContext(
                data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(strip, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return Int(pixel[0])
    }
}
