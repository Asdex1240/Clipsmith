import Foundation

extension Project {
    var clipMarkerTimes: [TimeInterval] {
        tracks.flatMap(\.clips).flatMap(\.markerTimesOnTimeline)
    }

    @discardableResult
    mutating func toggleClipMarker(on id: Clip.ID, at time: TimeInterval) -> ClipMarker.ID? {
        guard let position = location(of: id), !tracks[position.track].isLocked,
            tracks[position.track].clips[position.clip].contains(timelineTime: time)
        else { return nil }
        return tracks[position.track].clips[position.clip].toggleMarker(atTimelineTime: time)
    }

    mutating func renameClipMarker(_ markerID: ClipMarker.ID, of id: Clip.ID, to name: String) {
        guard let position = location(of: id),
            let index = tracks[position.track].clips[position.clip].markers.firstIndex(where: {
                $0.id == markerID
            })
        else { return }
        tracks[position.track].clips[position.clip].markers[index].name = name
    }

    mutating func removeClipMarker(_ markerID: ClipMarker.ID, of id: Clip.ID) {
        guard let position = location(of: id) else { return }
        tracks[position.track].clips[position.clip].markers.removeAll { $0.id == markerID }
    }
}
