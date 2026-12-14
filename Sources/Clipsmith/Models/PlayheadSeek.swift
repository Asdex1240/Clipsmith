import Foundation

enum PlayheadSeek {
    static func isNeeded(
        to target: TimeInterval, playerTime: TimeInterval,
        lastReportedByPlayback: TimeInterval?, tolerance: TimeInterval
    ) -> Bool {
        guard target != lastReportedByPlayback else { return false }
        return abs(playerTime - target) > tolerance
    }
}
