import AVFoundation
import XCTest
@testable import Clipsmith

final class WaveformConcurrencyTests: XCTestCase {
    private static let fileCount = ProcessInfo.processInfo.activeProcessorCount * 3
    private static let secondsPerFile = 20.0
    private static let sampleRate = 44_100.0

    func testReadingManyWaveformsAtOnceFinishes() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        let urls = try (0..<Self.fileCount).map { try makeAudio(named: $0, in: directory) }
        let finished = expectation(description: "every waveform was read")
        finished.expectedFulfillmentCount = urls.count

        for url in urls {
            Task {
                let peaks = await AVWaveformGenerator().peaks(for: url)
                if !peaks.isEmpty { finished.fulfill() }
            }
        }

        await fulfillment(of: [finished], timeout: 60)
    }

    private func makeAudio(named index: Int, in directory: URL) throws -> URL {
        let url = directory.appendingPathComponent("\(index).caf")
        let format = try XCTUnwrap(
            AVAudioFormat(standardFormatWithSampleRate: Self.sampleRate, channels: 1))
        let frames = AVAudioFrameCount(Self.sampleRate * Self.secondsPerFile)
        let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames))
        buffer.frameLength = frames
        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        try file.write(from: buffer)
        return url
    }
}
