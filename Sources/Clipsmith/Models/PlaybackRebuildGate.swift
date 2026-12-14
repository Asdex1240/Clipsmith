import Foundation

struct PlaybackRebuildGate {
    private(set) var hasDeferredRebuild = false

    mutating func cachesChanged(isPlaying: Bool) -> Bool {
        guard isPlaying else { return true }
        hasDeferredRebuild = true
        return false
    }

    mutating func playbackChanged(isPlaying: Bool) -> Bool {
        guard !isPlaying, hasDeferredRebuild else { return false }
        hasDeferredRebuild = false
        return true
    }
}
