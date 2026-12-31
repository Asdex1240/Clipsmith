public struct ABCRule {
    public static let limit = 30

    private let baseline: [String: Int]

    public init(baseline: [String: Int]) {
        self.baseline = baseline
    }

    public func violations(in files: [SourceFile]) -> [String] {
        Self.measure(files).compactMap { key, magnitude in
            let allowed = baseline[key] ?? Self.limit
            guard magnitude > allowed else { return nil }
            return "\(key): ABC \(magnitude), maximum \(allowed)"
        }
        .sorted()
    }

    public static func currentBaseline(of files: [SourceFile]) -> [String: Int] {
        measure(files).filter { $0.value > limit }
    }

    static func measure(_ files: [SourceFile]) -> [String: Int] {
        let scores = files.flatMap(functionScores)
        let entries = scores.map { ($0.key, Int($0.score.magnitude.rounded())) }
        return Dictionary(entries, uniquingKeysWith: max)
    }

    static func functionScores(in file: SourceFile) -> [FunctionScore] {
        let collector = FunctionCollector(path: file.path)
        collector.walk(file.tree)
        return collector.functions
    }
}
