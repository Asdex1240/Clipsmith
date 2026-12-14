import Foundation

struct ClipMarker: Codable, Identifiable, Equatable {
    var id = UUID()
    var sourceTimeInSeconds: TimeInterval
    var name = ""
}
