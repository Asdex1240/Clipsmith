import XCTest

@testable import Clipsmith

@MainActor
final class ClipMarkerTests: XCTestCase {
    private var store = ProjectStore(project: Project(name: "Markers"))
    private var clipID: Clip.ID!

    private var mainTrackID: Track.ID { store.project.track(withRole: .main)!.id }
    private var clip: Clip { store.project.clip(withID: clipID)! }

    override func setUp() async throws {
        store = ProjectStore(project: Project(name: "Markers"))
        store.addMedia(TestClips.mediaItem(duration: 10), toTrack: mainTrackID, at: 0)
        clipID = try XCTUnwrap(store.selectedClipID)
    }

    private func addClipMarker(at time: TimeInterval) {
        store.selectClip(clipID)
        store.movePlayhead(to: time)
        store.toggleMarkerAtPlayhead()
    }

    // MARK: Adding

    func testMWithTheSelectedClipUnderThePlayheadMarksTheClip() {
        addClipMarker(at: 4)

        XCTAssertEqual(clip.markers.map(\.sourceTimeInSeconds), [4])
        XCTAssertTrue(store.project.markers.isEmpty)
    }

    func testMWithoutASelectionMarksTheTimeline() {
        store.selectClip(nil)
        store.movePlayhead(to: 4)

        store.toggleMarkerAtPlayhead()

        XCTAssertTrue(clip.markers.isEmpty)
        XCTAssertEqual(store.project.markers.map(\.timeInSeconds), [4])
    }

    func testMMarksTheTimelineWhenThePlayheadIsOutsideTheSelectedClip() {
        store.mutate { $0.moveClip(self.clipID, toTrack: self.mainTrackID, startingAt: 5) }
        store.selectClip(clipID)
        store.movePlayhead(to: 2)

        store.toggleMarkerAtPlayhead()

        XCTAssertTrue(clip.markers.isEmpty)
        XCTAssertEqual(store.project.markers.count, 1)
    }

    func testALockedClipIsNotMarked() {
        store.toggleLock(ofTrack: mainTrackID)

        addClipMarker(at: 4)

        XCTAssertTrue(clip.markers.isEmpty)
        XCTAssertEqual(store.project.markers.count, 1)
    }

    func testMAgainOnTheSameSpotRemovesTheClipMarker() {
        addClipMarker(at: 4)

        addClipMarker(at: 4)

        XCTAssertTrue(clip.markers.isEmpty)
    }

    func testRenamingAndRemovingAClipMarker() throws {
        addClipMarker(at: 4)
        let markerID = try XCTUnwrap(clip.markers.first?.id)

        store.renameClipMarker(markerID, of: clipID, to: "Hook")
        XCTAssertEqual(clip.markers.first?.name, "Hook")

        store.removeClipMarker(markerID, of: clipID)
        XCTAssertTrue(clip.markers.isEmpty)
    }

    func testAddingAClipMarkerCanBeUndone() {
        addClipMarker(at: 4)

        store.undo()

        XCTAssertTrue(clip.markers.isEmpty)
    }

    // MARK: Following the clip

    func testTheMarkerMovesWithTheClip() {
        addClipMarker(at: 4)

        store.mutate { $0.moveClip(self.clipID, toTrack: self.mainTrackID, startingAt: 6) }

        XCTAssertEqual(clip.markerTimesOnTimeline, [10])
    }

    func testTheMarkerStaysOnTheSameFrameWhenTheClipIsTrimmed() {
        addClipMarker(at: 4)

        store.mutate { $0.trimClip(self.clipID, edge: .leading, to: 2) }

        XCTAssertEqual(clip.markerTimesOnTimeline, [4])
    }

    func testTrimmingPastAMarkerHidesItAndTrimmingBackShowsItAgain() {
        addClipMarker(at: 4)

        store.mutate { $0.trimClip(self.clipID, edge: .trailing, to: 3) }
        XCTAssertTrue(clip.visibleMarkers.isEmpty)

        store.mutate { $0.trimClip(self.clipID, edge: .trailing, to: 8) }
        XCTAssertEqual(clip.markerTimesOnTimeline, [4])
    }

    func testSplittingKeepsTheMarkerOnlyInTheHalfThatShowsIt() {
        addClipMarker(at: 7)
        store.movePlayhead(to: 5)

        store.splitAtPlayhead()

        let halves = store.project.track(withRole: .main)!.clips
        XCTAssertEqual(halves.count, 2)
        XCTAssertEqual(halves[0].markerTimesOnTimeline, [])
        XCTAssertEqual(halves[1].markerTimesOnTimeline, [7])
    }

    func testDoubleSpeedBringsTheMarkerCloserToTheStart() {
        addClipMarker(at: 4)

        store.setSpeed(of: clipID, to: 2)

        XCTAssertEqual(clip.markerTimesOnTimeline.first ?? 0, 2, accuracy: 1e-9)
    }

    // MARK: Navigation and snapping

    func testClipMarkersAreEditPointsAndSnapPoints() {
        addClipMarker(at: 4)

        XCTAssertTrue(store.project.snapPoints(excluding: nil, playhead: 0).contains(4))
        store.movePlayhead(to: 1)
        store.goToNextEdit()
        XCTAssertEqual(store.playheadInSeconds, 4, accuracy: 1e-9)
    }

    func testAMovingClipDoesNotSnapToItsOwnMarkers() {
        addClipMarker(at: 4)

        let points = store.project.snapPoints(excluding: clipID, playhead: 0)

        XCTAssertFalse(points.contains(4))
    }

    // MARK: Saving

    func testClipMarkersSurviveSavingAndOldClipsHaveNone() throws {
        addClipMarker(at: 4)

        let decoded = try JSONDecoder().decode(Clip.self, from: JSONEncoder().encode(clip))
        let plainJSON = try JSONEncoder().encode(TestClips.video(start: 0))

        XCTAssertEqual(decoded.markers, clip.markers)
        XCTAssertFalse(String(decoding: plainJSON, as: UTF8.self).contains("markers"))
    }

    func testExtractedAudioDoesNotCopyTheMarkers() throws {
        addClipMarker(at: 4)

        var project = store.project

        let audioID = try XCTUnwrap(project.detachAudio(ofClip: clipID))

        XCTAssertEqual(project.clip(withID: audioID)?.markers, [])
    }
}
