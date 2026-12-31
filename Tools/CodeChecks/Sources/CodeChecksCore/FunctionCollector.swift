import SwiftSyntax

final class FunctionCollector: SyntaxVisitor {
    private let path: String
    private var typeNames: [String] = []
    private(set) var functions: [FunctionScore] = []

    init(path: String) {
        self.path = path
        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name.text)
    }

    override func visitPost(_ node: StructDeclSyntax) {
        typeNames.removeLast()
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name.text)
    }

    override func visitPost(_ node: ClassDeclSyntax) {
        typeNames.removeLast()
    }

    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name.text)
    }

    override func visitPost(_ node: EnumDeclSyntax) {
        typeNames.removeLast()
    }

    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name.text)
    }

    override func visitPost(_ node: ActorDeclSyntax) {
        typeNames.removeLast()
    }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.extendedType.trimmedDescription)
    }

    override func visitPost(_ node: ExtensionDeclSyntax) {
        typeNames.removeLast()
    }

    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        let labels = node.signature.parameterClause.parameters
            .map { "\($0.firstName.text):" }
            .joined()
        record("\(node.name.text)(\(labels))", body: node.body)
        return .visitChildren
    }

    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        let labels = node.signature.parameterClause.parameters
            .map { "\($0.firstName.text):" }
            .joined()
        record("init(\(labels))", body: node.body)
        return .visitChildren
    }

    override func visit(_ node: PatternBindingSyntax) -> SyntaxVisitorContinueKind {
        record(node.pattern.trimmedDescription, body: node.accessorBlock)
        return .visitChildren
    }

    private func enter(_ name: String) -> SyntaxVisitorContinueKind {
        typeNames.append(name)
        return .visitChildren
    }

    private func record(_ name: String, body: (some SyntaxProtocol)?) {
        guard let body else { return }
        let counter = ABCCounter(viewMode: .sourceAccurate)
        counter.walk(body)
        let qualifiedName = (typeNames + [name]).joined(separator: ".")
        functions.append(FunctionScore(key: "\(path) \(qualifiedName)", score: counter.score))
    }
}
