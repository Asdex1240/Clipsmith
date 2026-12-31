public struct ABCScore: Equatable, Sendable {
    public var assignments = 0
    public var branches = 0
    public var conditions = 0

    public var magnitude: Double {
        let squares =
            assignments * assignments + branches * branches + conditions * conditions
        return Double(squares).squareRoot()
    }
}
