import XCTest

@testable import CodeChecksCore

final class LayerRuleTests: XCTestCase {
    func testModelsMustNotImportUIFrameworks() {
        let model = SourceFile(path: "Sources/App/Models/Clip.swift", contents: "import SwiftUI")

        XCTAssertEqual(LayerRule().violations(in: [model]).count, 1)
    }

    func testEngineMustNotUseTypesFromViews() {
        let view = SourceFile(path: "Sources/App/Views/Panel.swift", contents: "struct Panel {}")
        let engine = SourceFile(
            path: "Sources/App/Engine/Builder.swift", contents: "let panel = Panel()")

        XCTAssertEqual(LayerRule().violations(in: [view, engine]).count, 1)
    }

    func testViewsMayUseModels() {
        let model = SourceFile(path: "Sources/App/Models/Clip.swift", contents: "struct Clip {}")
        let view = SourceFile(
            path: "Sources/App/Views/Panel.swift", contents: "import SwiftUI\nlet clip = Clip()")

        XCTAssertEqual(LayerRule().violations(in: [model, view]), [])
    }
}
