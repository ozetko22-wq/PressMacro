import SwiftUI

@main struct PressMacroApp: App { var body: some Scene { WindowGroup { ContentView() } } }

struct ContentView: View {
    @StateObject var e = Engine()
    @State var json = ""
    var body: some View {
        NavigationView { Form {
            Section("Start") {
                Picker("Start by", selection: $e.triggerMode) { Text("Countdown").tag(0); Text("Volume button").tag(1) }.pickerStyle(.segmented)
                if e.triggerMode == 0 { Stepper("Countdown: \(e.countdown) s", value: $e.countdown, in: 1...30) }
                else { Text("Tap Start, open the game, press a volume button when the race timer begins.").font(.footnote) }
                Button(e.running ? "Stop" : "Start") { e.toggle() }.font(.headline)
                Text(e.status).foregroundColor(.secondary)
            }
            Section("Screen") {
                Picker("Orientation", selection: $e.orientation) { Text("Portrait").tag(0); Text("Landscape A").tag(1); Text("Landscape B").tag(2) }.pickerStyle(.segmented)
                Text("If taps land mirrored, switch Landscape A and B.").font(.footnote)
                Stepper("Send early: \(Int(e.latencyMs)) ms", value: $e.latencyMs, in: 0...400, step: 10)
            }
            Section("Tap spots") {
                ForEach($e.plan.buttons) { $b in
                    VStack(alignment: .leading) {
                        Text("\(b.name)  X \(Int(b.x * 100))%  Y \(Int(b.y * 100))%").bold()
                        Slider(value: $b.x, in: 0...1); Slider(value: $b.y, in: 0...1)
                        Button("Test tap in 3 s") { e.testTap(b) }
                    }
                }
            }
            Section("Plan (\(e.plan.events.count) presses)") {
                TextEditor(text: $json).frame(minHeight: 120).font(.system(.footnote, design: .monospaced))
                Button("Load plan JSON from Press Planner") { e.load(json: json) }
            }
        }.navigationTitle("Press Macro") }.navigationViewStyle(.stack)
    }
}
