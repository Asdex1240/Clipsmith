import CodeChecksCore
import Foundation

@main
struct CodeChecks {
    private static let sourcesDirectory = "Sources"
    private static let baselinePath = "Tools/CodeChecks/abc-baseline.json"
    private static let updateFlag = "--update-baseline"

    static func main() throws {
        let files = try sourceFiles()
        if CommandLine.arguments.contains(updateFlag) {
            try writeBaseline(ABCRule.currentBaseline(of: files))
            return
        }
        let abc = ABCRule(baseline: try readBaseline())
        let violations = LayerRule().violations(in: files) + abc.violations(in: files)
        for violation in violations {
            print("::error::\(violation)")
        }
        if violations.isEmpty {
            print("Layers and ABC: \(files.count) files checked, no violations")
        } else {
            exit(1)
        }
    }

    private static func sourceFiles() throws -> [SourceFile] {
        let paths = try FileManager.default.subpathsOfDirectory(atPath: sourcesDirectory)
        let swiftPaths = paths.filter { $0.hasSuffix(".swift") }.sorted()
        guard !swiftPaths.isEmpty else { throw CocoaError(.fileNoSuchFile) }
        return try swiftPaths.map { relativePath in
            let path = "\(sourcesDirectory)/\(relativePath)"
            let contents = try String(contentsOfFile: path, encoding: .utf8)
            return SourceFile(path: path, contents: contents)
        }
    }

    private static func readBaseline() throws -> [String: Int] {
        let data = try Data(contentsOf: URL(fileURLWithPath: baselinePath))
        return try JSONDecoder().decode([String: Int].self, from: data)
    }

    private static func writeBaseline(_ baseline: [String: Int]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        try encoder.encode(baseline).write(to: URL(fileURLWithPath: baselinePath))
        print("Baseline written with \(baseline.count) functions")
    }
}
