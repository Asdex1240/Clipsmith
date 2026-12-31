import Foundation

extension Project {
    mutating func toggleMagnet(ofTrack id: Track.ID) {
        guard let index = tracks.firstIndex(where: { $0.id == id }),
            tracks[index].role.canBeMagnetic, !tracks[index].isLocked
        else { return }
        tracks[index].isMagnetic.toggle()
        closeMagneticGaps()
    }

    mutating func closeMagneticGaps() {
        for index in tracks.indices where tracks[index].isMagnetic && !tracks[index].isLocked {
            tracks[index].closeGaps()
        }
    }

    mutating func trimMagneticClip(_ original: Clip, edge: ClipEdge, to time: TimeInterval) {
        guard let position = location(of: original.id), !tracks[position.track].isLocked else {
            return
        }
        var trimmed: Clip
        switch edge {
        case .leading: trimmed = original.trimmedLeading(to: time, notBefore: -.infinity)
        case .trailing: trimmed = original.trimmedTrailing(to: time, notAfter: .infinity)
        }
        trimmed.startInSeconds = original.startInSeconds
        tracks[position.track].clips[position.clip] = trimmed
        closeMagneticGaps()
    }
}
