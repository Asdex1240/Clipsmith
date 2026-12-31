import Foundation

extension Project {
    func groupMembers(of id: Clip.ID) -> Set<Clip.ID> {
        guard let clip = clip(withID: id) else { return [] }
        guard let group = clip.groupID else { return [id] }
        return Set(tracks.flatMap(\.clips).filter { $0.groupID == group }.map(\.id))
    }

    func expandedToGroups(_ ids: Set<Clip.ID>) -> Set<Clip.ID> {
        ids.reduce(into: Set<Clip.ID>()) { result, id in result.formUnion(groupMembers(of: id)) }
    }

    var allClipIDs: Set<Clip.ID> {
        Set(tracks.flatMap(\.clips).map(\.id))
    }

    func snapPoints(excluding excludedIDs: Set<Clip.ID>, playhead: TimeInterval) -> [TimeInterval] {
        let otherClips = tracks.flatMap(\.clips).filter { !excludedIDs.contains($0.id) }
        let clipEdges = otherClips.flatMap { [$0.startInSeconds, $0.endInSeconds] }
        let clipMarkers = otherClips.flatMap(\.markerTimesOnTimeline)
        return [0, playhead] + clipEdges + clipMarkers + markers.map(\.timeInSeconds)
    }

    @discardableResult
    mutating func moveClips(_ requested: Set<Clip.ID>, by delta: TimeInterval) -> TimeInterval {
        let ids = unlocked(requested)
        var (lowest, highest) = movementLimits(of: ids)
        if let earliest = earliestMagneticStart(of: ids) { lowest = max(lowest, -earliest) }
        guard lowest.isFinite || highest.isFinite else { return 0 }
        guard lowest <= highest else { return 0 }
        let allowed = min(max(delta, lowest), highest)
        guard allowed != 0 else { return 0 }
        for trackIndex in tracks.indices {
            for clipIndex in tracks[trackIndex].clips.indices
            where ids.contains(tracks[trackIndex].clips[clipIndex].id) {
                tracks[trackIndex].clips[clipIndex].startInSeconds += allowed
            }
            settle(ids, inTrackAt: trackIndex)
        }
        return allowed
    }

    private func movementLimits(
        of ids: Set<Clip.ID>
    ) -> (lowest: TimeInterval, highest: TimeInterval) {
        var lowest = -Double.infinity
        var highest = Double.infinity
        for track in tracks where !track.isMagnetic {
            let moving = track.clips.filter { ids.contains($0.id) }
            let staying = track.clips.filter { !ids.contains($0.id) }
            for clip in moving {
                let previousEnd =
                    staying
                    .filter {
                        $0.endInSeconds <= clip.startInSeconds + Track.overlapToleranceInSeconds
                    }
                    .map(\.endInSeconds).max() ?? 0
                let nextStart =
                    staying
                    .filter {
                        $0.startInSeconds >= clip.endInSeconds - Track.overlapToleranceInSeconds
                    }
                    .map(\.startInSeconds).min() ?? .infinity
                lowest = max(lowest, previousEnd - clip.startInSeconds)
                highest = min(highest, nextStart - clip.endInSeconds)
            }
        }
        return (lowest, highest)
    }

    private func earliestMagneticStart(of ids: Set<Clip.ID>) -> TimeInterval? {
        tracks.filter(\.isMagnetic).flatMap(\.clips).filter { ids.contains($0.id) }
            .map(\.startInSeconds).min()
    }

    private mutating func settle(_ moved: Set<Clip.ID>, inTrackAt index: Int) {
        guard tracks[index].isMagnetic else {
            tracks[index].clips.sort { $0.startInSeconds < $1.startInSeconds }
            return
        }
        let moving = tracks[index].clips.filter { moved.contains($0.id) }
        tracks[index].clips.removeAll { moved.contains($0.id) }
        for clip in moving {
            tracks[index].insertMagnetically(clip, near: clip.startInSeconds)
        }
    }

    mutating func deleteClips(_ ids: Set<Clip.ID>) {
        for trackIndex in tracks.indices where !tracks[trackIndex].isLocked {
            tracks[trackIndex].clips.removeAll { ids.contains($0.id) }
        }
    }

    mutating func rippleDeleteClips(_ ids: Set<Clip.ID>, scope: RippleScope = .ownTracks) {
        let ordered = tracks.flatMap(\.clips).filter { ids.contains($0.id) }.sorted {
            $0.startInSeconds > $1.startInSeconds
        }
        for clip in ordered {
            guard let position = location(of: clip.id) else { continue }
            let current = tracks[position.track].clips[position.clip]
            if scope == .allTracks, tracks[position.track].role == .main {
                removeTimeRange(current.startInSeconds..<current.endInSeconds)
            } else {
                rippleDeleteClip(clip.id)
            }
        }
    }

    mutating func splitClips(_ ids: [Clip.ID], at time: TimeInterval) {
        var secondHalfGroups: [UUID: UUID] = [:]
        for id in ids {
            guard let before = location(of: id), splitClip(id, at: time) else { continue }
            guard let group = tracks[before.track].clips[before.clip].groupID else { continue }
            let newGroup = secondHalfGroups[group] ?? UUID()
            secondHalfGroups[group] = newGroup
            tracks[before.track].clips[before.clip + 1].groupID = newGroup
        }
    }

    @discardableResult
    mutating func group(_ ids: Set<Clip.ID>) -> Bool {
        guard ids.count >= 2 else { return false }
        let group = UUID()
        for trackIndex in tracks.indices {
            for clipIndex in tracks[trackIndex].clips.indices
            where ids.contains(tracks[trackIndex].clips[clipIndex].id) {
                tracks[trackIndex].clips[clipIndex].groupID = group
            }
        }
        return true
    }

    mutating func ungroup(_ ids: Set<Clip.ID>) {
        let groups = Set(
            tracks.flatMap(\.clips).filter { ids.contains($0.id) }.compactMap(\.groupID))
        for trackIndex in tracks.indices {
            for clipIndex in tracks[trackIndex].clips.indices {
                if let group = tracks[trackIndex].clips[clipIndex].groupID, groups.contains(group) {
                    tracks[trackIndex].clips[clipIndex].groupID = nil
                }
            }
        }
    }
}
