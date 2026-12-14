import Foundation

extension Clip {
    var visibleMarkers: [ClipMarker] {
        markers.filter {
            $0.sourceTimeInSeconds >= sourceStartInSeconds
                && $0.sourceTimeInSeconds <= sourceEndInSeconds
        }
    }

    var markerTimesOnTimeline: [TimeInterval] {
        visibleMarkers.map { timelineTime(forSourceTime: $0.sourceTimeInSeconds) }
    }

    func contains(timelineTime time: TimeInterval) -> Bool {
        time >= startInSeconds && time <= endInSeconds
    }

    mutating func toggleMarker(atTimelineTime time: TimeInterval) -> ClipMarker.ID? {
        let tolerance = Marker.toggleToleranceInSeconds
        if let existing = visibleMarkers.first(where: {
            abs(timelineTime(forSourceTime: $0.sourceTimeInSeconds) - time) <= tolerance
        }) {
            markers.removeAll { $0.id == existing.id }
            return nil
        }
        let marker = ClipMarker(sourceTimeInSeconds: sourceTime(forTimelineTime: time))
        markers.append(marker)
        markers.sort { $0.sourceTimeInSeconds < $1.sourceTimeInSeconds }
        return marker.id
    }
}
