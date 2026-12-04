import Foundation
import AVFoundation
import Darwin

final class Keepalive {
    private let engine = AVAudioEngine(), player = AVAudioPlayerNode()
    private var obs: NSKeyValueObservation?
    func start(onVolume: @escaping () -> Void) {
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.playback, options: [.mixWithOthers]); try? s.setActive(true)
        engine.attach(player)
        let fmt = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.connect(player, to: engine.mainMixerNode, format: fmt)
        let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: 44100)!; buf.frameLength = 44100 // silence
        player.scheduleBuffer(buf, at: nil, options: .loops)
        try? engine.start(); player.play()
        obs = s.observe(\.outputVolume, options: [.new]) { _, _ in onVolume() }
    }
    func stop() { obs = nil; player.stop(); engine.stop(); try? AVAudioSession.sharedInstance().setActive(false) }
}

final class Engine: ObservableObject {
    @Published var plan = Plan.measured
    @Published var status = "Idle"
    @Published var orientation = 1      // 0 portrait, 1 landscape A, 2 landscape B
    @Published var triggerMode = 0      // 0 countdown, 1 volume button
    @Published var countdown = 5
    @Published var latencyMs = 0.0
    @Published var running = false
    private var armed = false, cancel = false
    private let keep = Keepalive()
    private let q = DispatchQueue(label: "macro", qos: .userInteractive)

    // u,v are fractions of the screen as you see it; HID wants native portrait space.
    private func map(_ u: Double, _ v: Double) -> (Double, Double) {
        switch orientation { case 1: return (1 - v, u); case 2: return (v, 1 - u); default: return (u, v) }
    }
    private func touch(_ finger: Int, _ b: Btn, _ down: Bool) { let p = map(b.x, b.y); PMTouch(Int32(finger), p.0, p.1, down) }

    func load(json: String) {
        do { plan = try JSONDecoder().decode(Plan.self, from: Data(json.utf8)); status = "Loaded \(plan.events.count) presses" }
        catch { status = "Bad JSON: use Press Planner's JSON export" }
    }
    func testTap(_ b: Btn) {
        status = "Tapping \(b.name) in 3 s - switch to the game"
        q.async { _ = PMInit(); sleep(3); self.touch(0, b, true); usleep(120_000); self.touch(0, b, false)
                  DispatchQueue.main.async { self.status = PMInit() ? "Test tap sent" : "Injector failed: missing entitlements?" } }
    }
    func toggle() {
        if running { stop(); return }
        running = true; cancel = false
        keep.start { [weak self] in self?.volume() }
        if triggerMode == 0 {
            status = "Starting in \(countdown) s - open the game"
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(countdown)) { self.fire() }
        } else { armed = true; status = "Armed. Press a volume button when the race starts." }
    }
    private func volume() { if armed { armed = false; fire() } }
    func stop() { cancel = true; armed = false; running = false; keep.stop(); status = "Stopped" }
    private func fire() {
        guard running, !cancel else { return }
        status = "Running"
        let plan = self.plan, lat = latencyMs / 1000
        q.async {
            guard PMInit() else { DispatchQueue.main.async { self.status = "Injector failed: missing entitlements?"; self.stop() }; return }
            var tb = mach_timebase_info_data_t(); mach_timebase_info(&tb)
            func ticks(_ s: Double) -> UInt64 { UInt64(max(0, s) * 1e9 * Double(tb.denom) / Double(tb.numer)) }
            var acts: [(Double, Bool, Int, Btn)] = []
            for e in plan.events { if let i = plan.buttons.firstIndex(where: { $0.id == e.b }) {
                acts.append((e.s, true, i, plan.buttons[i])); acts.append((e.e, false, i, plan.buttons[i])) } }
            acts.sort { $0.0 < $1.0 }
            let t0 = mach_absolute_time()
            for a in acts {
                if self.cancel { break }
                mach_wait_until(t0 + ticks(a.0 - lat))
                self.touch(a.2, a.3, a.1)
            }
            DispatchQueue.main.async { if !self.cancel { self.status = "Done"; self.running = false; self.keep.stop() } }
        }
    }
}
