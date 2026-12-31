import XCTest
@testable import Clipsmith

@MainActor
final class CutExtensionTests: XCTestCase {
    private func storeWithMiddleCut(speed: Double = 1) -> ProjectStore {
        var clip = Clip(
            sourceURL: URL(fileURLWithPath: "/tmp/a.mov"), mediaKind: .video, startInSeconds: 0,
            sourceStartInSeconds: 0, sourceEndInSeconds: 10, sourceDurationInSeconds: 10)
        clip.speed = speed
        var track = Track(role: .main)
        track.clips = [clip]
        let store = ProjectStore(project: Project(name: "Cut", tracks: [track]))
        store.toggleSnapping()
        store.toggleMagnet(ofTrack: track.id)
        for time in [4 / speed, 6 / speed] {
            store.movePlayhead(to: time)
            store.splitAtPlayhead()
            store.selectClip(nil)
        }
        store.selectClip(clips(store)[1].id)
        store.deleteSelectedClip()
        return store
    }

    private func clips(_ store: ProjectStore) -> [Clip] {
        store.project.tracks[0].clips
    }

    func testTheLeftPieceCanBeExtendedIntoTheCut() {
        let store = storeWithMiddleCut()

        store.trimClip(clips(store)[0].id, edge: .trailing, near: 5)

        XCTAssertEqual(clips(store)[0].sourceEndInSeconds, 5)
        XCTAssertEqual(clips(store)[1].startInSeconds, 5)
    }

    func testTheRightPieceCanBeExtendedBackIntoTheCut() {
        let store = storeWithMiddleCut()
        let right = clips(store)[1]

        store.trimClip(right.id, edge: .leading, near: right.startInSeconds - 2)

        XCTAssertEqual(clips(store)[1].sourceStartInSeconds, 4)
        XCTAssertEqual(clips(store)[1].startInSeconds, 4)
        XCTAssertEqual(clips(store)[1].durationInSeconds, 6)
    }

    func testExtendingAFastPieceBackStopsAtTheStartOfTheFootage() {
        let store = storeWithMiddleCut(speed: 2)

        store.trimClip(clips(store)[1].id, edge: .leading, near: -100)

        XCTAssertEqual(clips(store)[1].sourceStartInSeconds, 0, accuracy: 1e-9)
        XCTAssertEqual(clips(store)[1].durationInSeconds, 5, accuracy: 1e-9)
    }
}
