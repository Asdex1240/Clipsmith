import Foundation

struct ClipMarkerActions {
    let onSeek: (TimeInterval) -> Void
    let onRename: (ClipMarker.ID, String) -> Void
    let onRemove: (ClipMarker.ID) -> Void
}
