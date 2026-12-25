// Synthetic inputs and a fake player. This test does not control any real app.
import Foundation
func logInfo(_ text: String, module: String) {}
func logDebug(_ text: String, module: String) {}
class NeteaseMusicController {
    var playing = true
    var pauses = 0
    var resumes = 0
    func isRunning() -> Bool { true }
    func isPlaying() -> Bool { playing }
    func pause() -> Bool {
        guard playing else { return false }
        pauses += 1
        playing = false
        return true
    }
    func play() -> Bool { playing = true; resumes += 1; return true }
}
class TestMonitor: MediaMonitorProtocol {
    var onStatusChanged: ((AudioMonitorStatus) -> Void)?
    var filter = ShortSoundFilter()
    var step = 0
    func startMonitoring() {}
    func stopMonitoring() {}
    func feed(_ ticks:Int, db:Double) {
        for _ in 0..<ticks {
            if let active = filter.update(db:db,at:Double(step)/100) {
                onStatusChanged?(.init(isOtherAppAudible:active))
            }
            step += 1
        }
    }
}
let player = NeteaseMusicController()
let monitor = TestMonitor()
let engine = StateTransitionEngine(musicController:player,mediaMonitor:monitor)
monitor.onStatusChanged = { engine.onAudioStatusChanged(status:$0) }
engine.start()
for ticks in [14, 55, 73, 99] {
    monitor.feed(ticks,db:-18)
    monitor.feed(40,db:-90)
    precondition(player.playing && player.pauses == 0)
}
monitor.feed(180,db:-18)
precondition(!player.playing && player.pauses == 1)
monitor.feed(140,db:-90)
RunLoop.main.run(until:Date().addingTimeInterval(1.3))
precondition(player.resumes == 0)
monitor.feed(60,db:-22)
RunLoop.main.run(until:Date().addingTimeInterval(0.95))
precondition(player.resumes == 0)
monitor.feed(300,db:-90)
RunLoop.main.run(until:Date().addingTimeInterval(2.4))
precondition(player.resumes == 1 && player.playing)
player.playing = false
monitor.feed(140,db:-17)
monitor.feed(300,db:-90)
RunLoop.main.run(until:Date().addingTimeInterval(2.4))
precondition(!player.playing && player.pauses == 1 && player.resumes == 1)
engine.stop()
print("PASS short sounds ignored, sustained sound paused, speech gap protected, restored once, manual pause respected")
