import Foundation

struct ProjectFile: Codable, Equatable {
    static let currentVersion = 3
    static let firstVersionWithBRollAudio = 3

    var version = ProjectFile.currentVersion
    var project: Project
    var library: [MediaItem]
    var bookmarks: [String: Data]
}
