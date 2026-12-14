import XCTest

@testable import Clipsmith

final class ProjectOpenQueueTests: XCTestCase {
    private let fileExtension = DocumentController.fileExtension

    func testAProjectFileWaitsUntilItIsTaken() {
        var queue = ProjectOpenQueue()
        let project = URL(fileURLWithPath: "/Videos/Vlog.clipsmith")

        queue.receive([project], fileExtension: fileExtension)

        XCTAssertEqual(queue.takePending(), project)
        XCTAssertNil(queue.takePending())
    }

    func testOtherFilesAreIgnored() {
        var queue = ProjectOpenQueue()

        queue.receive([URL(fileURLWithPath: "/Videos/clip.mp4")], fileExtension: fileExtension)

        XCTAssertNil(queue.pending)
    }

    func testTheLastProjectWinsAndTheExtensionIgnoresCase() {
        var queue = ProjectOpenQueue()
        let first = URL(fileURLWithPath: "/Videos/One.clipsmith")
        let last = URL(fileURLWithPath: "/Videos/Two.CLIPSMITH")

        queue.receive([first, URL(fileURLWithPath: "/a.mp4"), last], fileExtension: fileExtension)

        XCTAssertEqual(queue.pending, last)
    }

    func testANewFileReplacesOneThatWasNotOpenedYet() {
        var queue = ProjectOpenQueue()
        let older = URL(fileURLWithPath: "/Videos/Old.clipsmith")
        let newer = URL(fileURLWithPath: "/Videos/New.clipsmith")

        queue.receive([older], fileExtension: fileExtension)
        queue.receive([newer], fileExtension: fileExtension)

        XCTAssertEqual(queue.takePending(), newer)
    }
}
