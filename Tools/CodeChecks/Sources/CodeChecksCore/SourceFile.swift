import SwiftOperators
import SwiftParser
import SwiftSyntax

public struct SourceFile {
    public let path: String
    let tree: Syntax

    public init(path: String, contents: String) {
        self.path = path
        let parsed = Syntax(Parser.parse(source: contents))
        tree = OperatorTable.standardOperators.foldAll(parsed) { _ in }
    }
}
