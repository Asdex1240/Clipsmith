import XCTest

@testable import CodeChecksCore

final class ABCRuleTests: XCTestCase {
    private func file(_ contents: String) -> SourceFile {
        SourceFile(path: "Sources/App/Models/Sample.swift", contents: contents)
    }

    private func branchingFunction(calls: Int) -> SourceFile {
        let body = Array(repeating: "run()", count: calls).joined(separator: "\n")
        return file("func busy() {\n\(body)\n}")
    }

    func testCountsAssignmentsBranchesAndConditions() {
        let source = file(
            """
            func work(value: Int) {
                var total = value
                total += 1
                if total > 2 { log(total) } else { reset() }
            }
            """)

        let score = ABCRule.functionScores(in: source).first?.score

        XCTAssertEqual(score, ABCScore(assignments: 2, branches: 2, conditions: 3))
    }

    func testReportsNewFunctionAboveTheLimit() {
        let violations = ABCRule(baseline: [:]).violations(
            in: [branchingFunction(calls: ABCRule.limit + 1)])

        XCTAssertEqual(violations.count, 1)
    }

    func testBaselinedFunctionPassesUntilItGrows() {
        let original = branchingFunction(calls: 40)
        let rule = ABCRule(baseline: ABCRule.currentBaseline(of: [original]))

        XCTAssertEqual(rule.violations(in: [original]), [])
        XCTAssertEqual(rule.violations(in: [branchingFunction(calls: 41)]).count, 1)
    }
}
