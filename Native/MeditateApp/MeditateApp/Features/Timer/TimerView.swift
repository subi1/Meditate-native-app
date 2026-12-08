import SwiftUI; import AVFoundation

struct TimerView: View {
    @EnvironmentObject var state: AppState; @EnvironmentObject var audioEngine: AudioEngine
    @State private var pulse = false
    var progress: Double { guard state.timerTotal > 0 else { return 0 }; return 1 - Double(state.timerSeconds) / Double(state.timerTotal) }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                ZStack {
                    Circle().stroke(Color.white.opacity(0.08), lineWidth: 12).frame(width: 280, height: 280)
                    Circle().trim(from: 0, to: progress).stroke(LinearGradient(colors: [Color(hex: "64b5f6"), Color(hex: "90caf9")], startPoint: .topLeading, endPoint: .bottomTrailing), style: StrokeStyle(lineWidth: 12, lineCap: .round)).frame(width: 280, height: 280).rotationEffect(.degrees(-90)).animation(.linear(duration: 1), value: progress).shadow(color: Color(hex: "64b5f6").opacity(0.5), radius: progress > 0 ? 20 : 0)
                    VStack(spacing: 8) { Text(formatTime(state.timerSeconds)).font(.system(size: 72, weight: .ultraLight, design: .rounded)).monospacedDigit().foregroundColor(.white).contentTransition(.numericText()); Text(state.timerTotal == 0 ? "Open Timer" : "\(state.timerTotal / 60) min").font(.system(size: 14, weight: .medium)).foregroundColor(.white.opacity(0.5)).textCase(.uppercase).tracking(1) }
                }.scaleEffect(pulse && state.timerRunning ? 1.02 : 1.0).animation(state.timerRunning ? .easeInOut(duration: 1.5).repeatForever(autoreverses: true) : .default, value: pulse).onAppear { pulse = true }
                
                VStack(spacing: 12) {
                    Text("Quick Start").font(.system(size: 13, weight: .semibold)).foregroundColor(.white.opacity(0.5)).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 24)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 12) {
                        ForEach([0, 300, 600, 1200, 1800], id: \.self) { seconds in
                            PresetButton(title: seconds == 0 ? "Open" : "\(seconds / 60) min", isActive: state.timerTotal == seconds && !state.timerRunning, color: seconds == 0 ? .white.opacity(0.1) : Color(hex: "64b5f6").opacity(0.2)) { if !state.timerRunning { state.timerTotal = seconds; state.timerSeconds = seconds } }
                        }
                    }.padding(.horizontal, 24)
                }
                
                HStack(spacing: 24) {
                    Button { state.timerRunning = false; state.timerSeconds = state.timerTotal } label: { Label("Reset", systemImage: "arrow.counterclockwise").font(.system(size: 17, weight: .semibold)).frame(maxWidth: .infinity).padding(.vertical, 18).background(RoundedRectangle(cornerRadius: 18).fill(.ultraThinMaterial).overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.1), lineWidth: 1))).foregroundColor(.white.opacity(0.8)) }.buttonStyle(ScaleButtonStyle())
                    Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { state.timerRunning.toggle() } } label: { Label(state.timerRunning ? "Pause" : "Start", systemImage: state.timerRunning ? "pause.fill" : "play.fill").font(.system(size: 17, weight: .semibold)).frame(maxWidth: .infinity).padding(.vertical, 18).background(RoundedRectangle(cornerRadius: 18).fill(LinearGradient(colors: [Color(hex: "64b5f6"), Color(hex: "42a5f5")], startPoint: .leading, endPoint: .trailing)).shadow(color: Color(hex: "64b5f6").opacity(0.4), radius: 12, y: 6)).foregroundColor(.white) }.buttonStyle(ScaleButtonStyle())
                }.padding(.horizontal, 24).padding(.top, 8)
                
                SoundSelectorView().padding(.top, 16)
            }.padding(.vertical, 20)
        }
    }
    func formatTime(_ seconds: Int) -> String { let m = seconds / 60; let s = seconds % 60; return String(format: "%d:%02d", m, s) }
}

struct PresetButton: View { let title: String; let isActive: Bool; let color: Color; let action: () -> Void; var body: some View { Button(action: action) { Text(title).font(.system(size: 14, weight: .semibold)).foregroundColor(isActive ? .white : .white.opacity(0.7)).frame(maxWidth: .infinity).padding(.vertical, 14).background(RoundedRectangle(cornerRadius: 14).fill(isActive ? Color(hex: "64b5f6") : Color.white.opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(isActive ? 0 : 0.1), lineWidth: 1))) }.buttonStyle(ScaleButtonStyle()) } }

struct ScaleButtonStyle: ButtonStyle { func makeBody(configuration: Configuration) -> some View { configuration.label.scaleEffect(configuration.isPressed ? 0.96 : 1).animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed) } }

struct SoundSelectorView: View {
    @EnvironmentObject var state: AppState
    let sounds = [(id: Sound.none, name: "Silence", icon: "speaker.slash.fill", color: Color.white.opacity(0.3)), (id: Sound.peaceful, name: "Peaceful", icon: "sparkles", color: Color(hex: "ce93d8")), (id: Sound.rain, name: "Rain", icon: "cloud.rain.fill", color: Color(hex: "64b5f6")), (id: Sound.ocean, name: "Ocean", icon: "waves", color: Color(hex: "42a5f5")), (id: Sound.forest, name: "Forest", icon: "leaf.fill", color: Color(hex: "81c784")), (id: Sound.fire, name: "Fire", icon: "flame.fill", color: Color(hex: "ffb74d")), (id: Sound.bowl, name: "Bowl", icon: "music.note", color: Color(hex: "ce93d8")), (id: Sound.whitenoise, name: "White", icon: "waveform", color: Color.white.opacity(0.5)), (id: Sound.brownnoise, name: "Brown", icon: "waveform.path", color: Color.white.opacity(0.4))]
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack { Text("Ambient Sounds").font(.system(size: 13, weight: .semibold)).foregroundColor(.white.opacity(0.5)); Spacer(); HStack(spacing: 8) { Image(systemName: "speaker.wave.1.fill").foregroundColor(.white.opacity(0.5)).font(.system(size: 14)); Slider(value: Binding(get: { state.soundVolume }, set: { state.soundVolume = $0 }), in: 0...1).frame(width: 80).accentColor(Color(hex: "64b5f6")) }.frame(width: 120) }.padding(.horizontal, 24)
            ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 12) { ForEach(sounds, id: \.id) { sound in SoundButton(sound: sound, isSelected: state.selectedSound == sound.id) { state.selectedSound = sound.id } } }.padding(.horizontal, 24) }
        }
    }
}

struct SoundButton: View { let sound: (id: Sound, name: String, icon: String, color: Color); let isSelected: Bool; let action: () -> Void; var body: some View { Button(action: action) { VStack(spacing: 8) { ZStack { Circle().fill(isSelected ? sound.color : Color.white.opacity(0.05)).frame(width: 56, height: 56).overlay(Circle().stroke(Color.white.opacity(isSelected ? 0 : 0.1), lineWidth: 1)); Image(systemName: sound.icon).font(.system(size: 22, weight: .medium)).foregroundColor(isSelected ? .white : .white.opacity(0.6)) }; Text(sound.name).font(.system(size: 11, weight: .medium)).foregroundColor(isSelected ? .white : .white.opacity(0.5)).lineLimit(1) }.frame(width: 72) }.buttonStyle(ScaleButtonStyle()) } }

struct ScaleButtonStyle: ButtonStyle { func makeBody(configuration: Configuration) -> some View { configuration.label.scaleEffect(configuration.isPressed ? 0.96 : 1).animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed) } }