import Foundation

extension Track {
    mutating func closeGaps() {
        var cursor: TimeInterval = 0
        for index in clips.indices {
            clips[index].startInSeconds = cursor
            cursor = clips[index].endInSeconds
        }
    }

    func magneticSlot(
        near proposed: TimeInterval, excluding excludedID: Clip.ID?
    ) -> (index: Int, start: TimeInterval) {
        var others = self
        others.clips.removeAll { $0.id == excludedID }
        others.closeGaps()
        let index = others.clips.prefix {
            $0.startInSeconds + $0.durationInSeconds / 2 < proposed
        }.count
        guard index > 0 else { return (0, 0) }
        return (index, others.clips[index - 1].endInSeconds)
    }

    mutating func insertMagnetically(_ clip: Clip, near proposed: TimeInterval) {
        let slot = magneticSlot(near: proposed, excluding: clip.id)
        clips.insert(clip, at: slot.index)
        closeGaps()
    }
}
