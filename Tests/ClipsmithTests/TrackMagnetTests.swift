import XCTest
@testable import Clipsmith

@MainActor
final class TrackMagnetTests: XCTestCase {
    private func clip(at start: TimeInterval, seconds: TimeInterval = 10) -> Clip {
        Clip(
            sourceURL: URL(fileURLWithPath: "/tmp/a.mov"), mediaKind: .video,
            startInSeconds: start, sourceStartInSeconds: 0, sourceEndInSeconds: seconds,
            sourceDurationInSeconds: 60)
    }

    private func makeStore(_ clips: [Clip]) -> (ProjectStore, Track.ID) {
        var track = Track(role: .main)
        track.clips = clips
        let store = ProjectStore(project: Project(name: "Magnet", tracks: [track]))
        store.toggleSnapping()
        store.toggleMagnet(ofTrack: track.id)
        return (store, track.id)
    }

    private func starts(_ store: ProjectStore) -> [TimeInterval] {
        store.project.tracks[0].clips.map(\.startInSeconds)
    }

    private func ids(_ store: ProjectStore) -> [Clip.ID] {
        store.project.tracks[0].clips.map(\.id)
    }

    func testTurningTheMagnetOnClosesExistingGaps() {
        let (store, _) = makeStore([clip(at: 5), clip(at: 30)])

        XCTAssertEqual(starts(store), [0, 10])
    }

    func testTurningTheMagnetOffKeepsTheClipsWhereTheyAre() {
        let (store, track) = makeStore([clip(at: 0), clip(at: 10)])

        store.toggleMagnet(ofTrack: track)
        store.selectClip(ids(store)[0])
        store.deleteSelectedClip()

        XCTAssertEqual(starts(store), [10])
    }

    func testDeletingAClipPullsTheFollowingOnes() {
        let (store, _) = makeStore([clip(at: 0), clip(at: 10), clip(at: 20)])

        store.selectClip(ids(store)[1])
        store.deleteSelectedClip()

        XCTAssertEqual(starts(store), [0, 10])
    }

    func testDraggingTheTrailingEdgeMovesTheFollowingClipBothWays() {
        let (store, _) = makeStore([clip(at: 0), clip(at: 10)])
        let first = ids(store)[0]

        store.trimClip(first, edge: .trailing, near: 6)
        XCTAssertEqual(starts(store), [0, 6])
        store.trimClip(first, edge: .trailing, near: 15)

        XCTAssertEqual(starts(store), [0, 15])
    }

    func testDraggingTheLeadingEdgeDoesNotAccumulateTheTrim() {
        let (store, _) = makeStore([clip(at: 0), clip(at: 10)])
        let first = ids(store)[0]

        store.trimClip(first, edge: .leading, near: 1)
        store.trimClip(first, edge: .leading, near: 2)
        store.endTrim()

        XCTAssertEqual(starts(store), [0, 8])
        XCTAssertEqual(store.project.tracks[0].clips[0].sourceStartInSeconds, 2)
    }

    func testDraggingAClipPastTheNextOneSwapsThem() {
        let (store, track) = makeStore([clip(at: 0), clip(at: 10)])
        let original = ids(store)

        store.moveClip(original[0], toTrack: track, near: 7)

        XCTAssertEqual(ids(store), [original[1], original[0]])
        XCTAssertEqual(starts(store), [0, 10])
    }

    func testDraggingASelectionReordersTheTrack() {
        let (store, _) = makeStore([clip(at: 0), clip(at: 10), clip(at: 20)])
        let original = ids(store)

        store.setSelection([original[1], original[2]], primary: original[1])
        store.moveSelection(draggedClip: original[1], near: 0)

        XCTAssertEqual(ids(store), [original[1], original[2], original[0]])
        XCTAssertEqual(starts(store), [0, 10, 20])
    }

    func testSlowingAClipPushesTheFollowingOnes() {
        let (store, _) = makeStore([clip(at: 0), clip(at: 10)])

        store.setSpeed(of: ids(store)[0], to: 0.5)

        XCTAssertEqual(starts(store), [0, 20])
    }

    func testTheMagnetIsSavedWithTheProject() throws {
        let (store, _) = makeStore([clip(at: 0)])

        let data = try JSONEncoder().encode(store.project.tracks[0])

        XCTAssertTrue(try JSONDecoder().decode(Track.self, from: data).isMagnetic)
    }
}
