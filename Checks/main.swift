import Foundation
import AVFoundation
func evaluate(_ samples:[Double]) -> [Int] {
    var filter = ShortSoundFilter()
    var events:[Int] = []
    for (i, v) in samples.enumerated() {
        if let result = filter.update(db:v, at:Double(i)*0.01) {
            events.append(result ? i : -i)
        }
    }
    return events
}
func on(_ ticks:Int) -> [Double] { Array(repeating:-20.0,count:ticks) }
func off(_ ticks:Int) -> [Double] { Array(repeating:-120.0,count:ticks) }
let delay = SoundDelay.milliseconds / 10
for duration in 1...delay { precondition(evaluate(on(duration)+off(260)).isEmpty) }
let long = evaluate(on(delay+100)+off(260))
precondition(long.count == 2 && long[0] == delay && abs(long[1]+delay+110) <= 1)
print("PASS threshold",delay * 10, "ms")
if delay == 100 {
    precondition(evaluate(on(72)+off(50)+on(72)+off(300)).isEmpty)
    precondition(evaluate(on(60)+off(14)+on(60)).first == 115)
    let speech = evaluate(on(120)+off(150)+on(43)+off(290)+on(70))
    precondition(speech.count == 4 && speech[2] == 272)
    print("PASS separated chimes, speech, resume guard",speech)
    let root = URL(fileURLWithPath:"/System/Library/Sounds")
    let urls = try FileManager.default.contentsOfDirectory(at:root,includingPropertiesForKeys:nil)
    for url in urls.sorted(by:{$0.path < $1.path}) where url.pathExtension == "aiff" {
        let file = try AVAudioFile(forReading:url)
        let format = file.processingFormat
        let audio = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:AVAudioFrameCount(file.length))!
        try file.read(into:audio)
        let frames = Int(audio.frameLength)
        let step = Int(format.sampleRate / 100)
        var levels:[Double] = []
        for i in stride(from:0,to:frames,by:step) {
            let end = min(frames,i+step)
            var sum = 0.0
            for ch in 0..<Int(format.channelCount) {
                let channel = audio.floatChannelData![ch]
                for j in i..<end { sum += Double(channel[j]*channel[j]) }
            }
            levels.append(10*log10(max(1e-16,sum/Double((end-i)*Int(format.channelCount)))))
        }
        print(url.lastPathComponent,levels.filter{$0 >= -55}.count, evaluate(levels + off(250)))
    }
}
