// CloudYield local modification, 2026-12-26. GPL-3.0.
// Keep the timing decision independent of CoreAudio, timers and the music player.
import Foundation

enum SoundDelay {
    static let key = "ShortSoundMilliseconds"
    static let choices = [20, 500, 800, 1000, 1500, 2000]
    static var milliseconds: Int {
        let stored = UserDefaults.standard.integer(forKey: key)
        return choices.contains(stored) ? stored : 1000
    }
    static func label(_ ms: Int) -> String {
        if ms == 20 { return "关闭（原版 0.02 秒）" }
        return String(format: "%g 秒", Double(ms) / 1000)
    }
}

// Called only on the evaluation queue. A gap in speech can preserve progress,
// but silent samples and missing callbacks never contribute audible seconds.
struct ShortSoundFilter {
    private(set) var active = false
    private var lastLoud: TimeInterval?
    private var previousWasLoud = false
    private var accumulated: TimeInterval = 0
    private var quietSince: TimeInterval?
    private var recentUntil: TimeInterval = 0
    private var thresholdMS = SoundDelay.milliseconds

    mutating func resetCandidate() {
        previousWasLoud = false
        accumulated = 0
        lastLoud = nil
        quietSince = nil
    }

    mutating func update(db: Double, at now: TimeInterval, on: Double = -55,
                         off: Double = -65, release: TimeInterval = 0.10) -> Bool? {
        if active {
            if db > off { quietSince = nil; return nil }
            if quietSince == nil { quietSince = now }
            guard now - (quietSince ?? now) >= release else { return nil }
            active = false
            resetCandidate()
            // While the player waits its original two seconds to resume,
            // a new phrase should cancel that resume without another full delay.
            recentUntil = now + 2.0
            return false
        }

        if let lastLoud, now - lastLoud > 0.22 { resetCandidate() }
        guard db >= on else { previousWasLoud = false; return nil }
        if lastLoud == nil { thresholdMS = SoundDelay.milliseconds }
        if previousWasLoud, let lastLoud {
            accumulated += min(0.03, max(0, now - lastLoud))
        }
        lastLoud = now
        previousWasLoud = true
        let delay = now < recentUntil ? 20 : thresholdMS
        guard accumulated + 1e-8 >= Double(delay) / 1000 else { return nil }
        active = true
        resetCandidate()
        return true
    }
}
