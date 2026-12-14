import Foundation

struct ProjectOpenQueue {
    private(set) var pending: URL?

    mutating func receive(_ urls: [URL], fileExtension: String) {
        guard let project = urls.last(where: { $0.pathExtension.lowercased() == fileExtension })
        else { return }
        pending = project
    }

    mutating func takePending() -> URL? {
        defer { pending = nil }
        return pending
    }
}
