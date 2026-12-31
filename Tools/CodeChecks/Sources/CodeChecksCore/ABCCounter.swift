import SwiftSyntax

final class ABCCounter: SyntaxVisitor {
    private static let comparisons: Set<String> = [
        "==", "!=", "<", ">", "<=", ">=", "===", "!==", "~=", "&&", "||", "??",
    ]
    private(set) var score = ABCScore()

    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        .skipChildren
    }

    override func visit(_ node: AssignmentExprSyntax) -> SyntaxVisitorContinueKind {
        score.assignments += 1
        return .visitChildren
    }

    override func visit(_ node: BinaryOperatorExprSyntax) -> SyntaxVisitorContinueKind {
        let name = node.operator.text
        if Self.comparisons.contains(name) {
            score.conditions += 1
        } else if name.hasSuffix("=") {
            score.assignments += 1
        }
        return .visitChildren
    }

    override func visit(_ node: InitializerClauseSyntax) -> SyntaxVisitorContinueKind {
        if node.parent?.is(PatternBindingSyntax.self) == true {
            score.assignments += 1
        }
        return .visitChildren
    }

    override func visit(_ node: FunctionCallExprSyntax) -> SyntaxVisitorContinueKind {
        score.branches += 1
        return .visitChildren
    }

    override func visit(_ node: IfExprSyntax) -> SyntaxVisitorContinueKind {
        score.conditions += 1
        if node.elseBody?.is(CodeBlockSyntax.self) == true {
            score.conditions += 1
        }
        return .visitChildren
    }

    override func visit(_ node: GuardStmtSyntax) -> SyntaxVisitorContinueKind {
        score.conditions += 1
        return .visitChildren
    }

    override func visit(_ node: WhileStmtSyntax) -> SyntaxVisitorContinueKind {
        score.conditions += 1
        return .visitChildren
    }

    override func visit(_ node: SwitchCaseSyntax) -> SyntaxVisitorContinueKind {
        score.conditions += 1
        return .visitChildren
    }

    override func visit(_ node: CatchClauseSyntax) -> SyntaxVisitorContinueKind {
        score.conditions += 1
        return .visitChildren
    }

    override func visit(_ node: TernaryExprSyntax) -> SyntaxVisitorContinueKind {
        score.conditions += 1
        return .visitChildren
    }
}
