import XCTest

@testable import Clipsmith

final class PlaybackStutterTests: XCTestCase {
    private let tolerance = 1.0 / 60

    func testThePlayheadReportedByPlaybackNeverSeeksBack() {
        let reported = 4.0

        let isNeeded = PlayheadSeek.isNeeded(
            to: reported, playerTime: 4.2, lastReportedByPlayback: reported,
            tolerance: tolerance)

        XCTAssertFalse(isNeeded)
    }

    func testMovingThePlayheadByHandSeeks() {
        let isNeeded = PlayheadSeek.isNeeded(
            to: 10, playerTime: 4.2, lastReportedByPlayback: 4, tolerance: tolerance)

        XCTAssertTrue(isNeeded)
    }

    func testAPlayheadAlreadyUnderThePlayerDoesNotSeek() {
        let isNeeded = PlayheadSeek.isNeeded(
            to: 4.005, playerTime: 4, lastReportedByPlayback: nil, tolerance: tolerance)

        XCTAssertFalse(isNeeded)
    }

    func testCachesReadyWhilePausedRebuildAtOnce() {
        var gate = PlaybackRebuildGate()

        let rebuildsNow = gate.cachesChanged(isPlaying: false)

        XCTAssertTrue(rebuildsNow)
        XCTAssertFalse(gate.hasDeferredRebuild)
    }

    func testCachesReadyWhilePlayingWaitForThePause() {
        var gate = PlaybackRebuildGate()

        let rebuildsNow = gate.cachesChanged(isPlaying: true)
        let rebuildsWhileStillPlaying = gate.playbackChanged(isPlaying: true)
        let rebuildsOnPause = gate.playbackChanged(isPlaying: false)

        XCTAssertFalse(rebuildsNow)
        XCTAssertFalse(rebuildsWhileStillPlaying)
        XCTAssertTrue(rebuildsOnPause)
        XCTAssertFalse(gate.hasDeferredRebuild)
    }

    func testPausingWithNothingDeferredDoesNotRebuild() {
        var gate = PlaybackRebuildGate()

        let rebuilds = gate.playbackChanged(isPlaying: false)

        XCTAssertFalse(rebuilds)
    }
}
