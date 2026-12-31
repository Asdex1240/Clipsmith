import SwiftSyntax

public struct LayerRule {
    private struct Layer {
        let name: String
        let forbiddenImports: Set<String>
        let forbiddenLayers: [String]
    }

    private static let layers = [
        Layer(
            name: "Models",
            forbiddenImports: ["SwiftUI", "AppKit", "AVFoundation", "AVKit"],
            forbiddenLayers: ["Engine", "Persistence", "Stores", "Views"]
        ),
        Layer(
            name: "Engine",
            forbiddenImports: ["SwiftUI", "AVKit"],
            forbiddenLayers: ["Stores", "Views"]
        ),
    ]

    public init() {}

    public func violations(in files: [SourceFile]) -> [String] {
        Self.layers.flatMap { layer in
            let upperTypes = declaredTypes(in: files, layers: layer.forbiddenLayers)
            return files.filter { belongs($0, to: layer.name) }.flatMap { file in
                violations(in: file, of: layer, upperTypes: upperTypes)
            }
        }
    }

    private func violations(
        in file: SourceFile, of layer: Layer, upperTypes: Set<String>
    ) -> [String] {
        let references = ReferenceCollector(viewMode: .sourceAccurate)
        references.walk(file.tree)
        let imports = references.imports.intersection(layer.forbiddenImports).sorted().map {
            "\(file.path): \(layer.name) must not import \($0)"
        }
        let types = references.names.intersection(upperTypes).sorted().map {
            "\(file.path): \(layer.name) must not use \($0) from an upper layer"
        }
        return imports + types
    }

    private func declaredTypes(in files: [SourceFile], layers: [String]) -> Set<String> {
        let upperFiles = files.filter { file in layers.contains { belongs(file, to: $0) } }
        return Set(upperFiles.flatMap(topLevelTypeNames))
    }

    private func topLevelTypeNames(in file: SourceFile) -> [String] {
        guard let source = file.tree.as(SourceFileSyntax.self) else { return [] }
        return source.statements.compactMap { statement in
            let declaration = Syntax(statement.item)
            if let type = declaration.as(StructDeclSyntax.self) { return type.name.text }
            if let type = declaration.as(ClassDeclSyntax.self) { return type.name.text }
            if let type = declaration.as(EnumDeclSyntax.self) { return type.name.text }
            if let type = declaration.as(ActorDeclSyntax.self) { return type.name.text }
            return declaration.as(ProtocolDeclSyntax.self)?.name.text
        }
    }

    private func belongs(_ file: SourceFile, to layer: String) -> Bool {
        file.path.contains("/\(layer)/")
    }
}
