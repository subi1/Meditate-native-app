import SwiftUI

struct BreathingView: View {
    @EnvironmentObject var state: AppState; @State private var pulse = false
    let patterns = [BreathingPattern(name: "Box", inhale: 4, hold: 4, exhale: 4, holdOut: 4, color: Color(hex: "64b5f6")), BreathingPattern(name: "4-7-8", inhale: 4, hold: 7, exhale: 8, holdOut: 0, color: Color(hex: "81c784")), BreathingPattern(name: "Coherent", inhale: 5.5, hold: 0, exhale: 5.5, holdOut: 0, color: Color(hex: "ce93d8")), BreathingPattern(name: "Custom", inhale: 4, hold: 0, exhale: 6, holdOut: 0, color: Color(hex: "ffb74d"))]
    var totalDuration: Double { let p = state.selectedPattern; return p.inhale + p.hold + p.exhale + p.holdOut }
    var phaseProgress: Double { state.breathingProgress }
    
    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 12) {
                Text("Pattern").font(.system(size: 13, weight: .semibold)).foregroundColor(.white.opacity(0.5)).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 24)
                ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 12) {
                    ForEach(patterns) { pattern in PatternButton(pattern: pattern, isSelected: state.selectedPattern.id == pattern.id) { state.selectedPattern = pattern } } }.padding(.horizontal, 24)
                }
            }
            
            ZStack {
                Circle().stroke(Color.white.opacity(0.08), lineWidth: 16).frame(width: 300, height: 300)
                Circle().trim(from: 0, to: phaseProgress).stroke(LinearGradient(colors: [state.selectedPattern.color, state.selectedPattern.color.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing), style: StrokeStyle(lineWidth: 16, lineCap: .round)).frame(width: 300, height: 300).rotationEffect(.degrees(-90)).animation(.linear(duration: 0.1), value: phaseProgress).shadow(color: state.selectedPattern.color.opacity(0.5), radius: phaseProgress > 0 ? 25 : 0)
                VStack(spacing: 12) { Text(state.breathingPhase.rawValue).font(.system(size: 22, weight: .semibold)).foregroundColor(state.selectedPattern.color).textCase(.uppercase).tracking(2); Text("\(state.breathCount)").font(.system(size: 80, weight: .ultraLight, design: .rounded)).monospacedDigit().foregroundColor(.white).contentTransition(.numericText()); Text("Cycle \(state.currentCycle + 1)").font(.system(size: 14, weight: .medium)).foregroundColor(.white.opacity(0.5)) }
            }.scaleEffect(pulse && state.breathingRunning ? 1.03 : 1.0).animation(state.breathingRunning ? .easeInOut(duration: totalDuration).repeatForever(autoreverses: true) : .default, value: pulse).onAppear { pulse = true }
            
            HStack(spacing: 24) {
                Button { state.breathingRunning = false; state.currentCycle = 0; state.breathingProgress = 0 } label: { Label("Reset", systemImage: "arrow.counterclockwise").font(.system(size: 17, weight: .semibold)).frame(maxWidth: .infinity).padding(.vertical, 18).background(RoundedRectangle(cornerRadius: 18).fill(.ultraThinMaterial).overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.1), lineWidth: 1))).foregroundColor(.white.opacity(0.8)) }.buttonStyle(ScaleButtonStyle())
                Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { state.breathingRunning.toggle() } } label: { Label(state.breathingRunning ? "Pause" : "Start", systemImage: state.breathingRunning ? "pause.fill" : "play.fill").font(.system(size: 17, weight: .semibold)).frame(maxWidth: .infinity).padding(.vertical, 18).background(RoundedRectangle(cornerRadius: 18).fill(LinearGradient(colors: [state.selectedPattern.color, state.selectedPattern.color.opacity(0.8)], startPoint: .leading, endPoint: .trailing)).shadow(color: state.selectedPattern.color.opacity(0.4), radius: 12, y: 6)).foregroundColor(.white) }.buttonStyle(ScaleButtonStyle())
            }.padding(.horizontal, 24)
        }.padding(.vertical, 20)
    }
}

struct BreathingPattern: Identifiable { let id = UUID(); let name: String; let inhale: Double; let hold: Double; let exhale: Double; let holdOut: Double; let color: Color; static let box = BreathingPattern(name: "Box", inhale: 4, hold: 4, exhale: 4, holdOut: 4, color: Color(hex: "64b5f6")); static let fourSevenEight = BreathingPattern(name: "4-7-8", inhale: 4, hold: 7, exhale: 8, holdOut: 0, color: Color(hex: "81c784")); static let coherent = BreathingPattern(name: "Coherent", inhale: 5.5, hold: 0, exhale: 5.5, holdOut: 0, color: Color(hex: "ce93d8")); static let custom = BreathingPattern(name: "Custom", inhale: 4, hold: 0, exhale: 6, holdOut: 0, color: Color(hex: "ffb74d")); static let all = [box, fourSevenEight, coherent, custom] }

struct PatternButton: View { let pattern: BreathingPattern; let isSelected: Bool; let action: () -> Void; var body: some View { Button(action: action) { VStack(spacing: 6) { Text(pattern.name).font(.system(size: 14, weight: .semibold)).foregroundColor(isSelected ? .white : .white.opacity(0.7)); Text("\(Int(pattern.inhale))-\(Int(pattern.hold))-\(Int(pattern.exhale))\(pattern.holdOut > 0 ? "-\(Int(pattern.holdOut))" : "")").font(.system(size: 11, weight: .medium)).foregroundColor(isSelected ? pattern.color : .white.opacity(0.4)) }.padding(.horizontal, 20).padding(.vertical, 12).background(Capsule().fill(isSelected ? pattern.color : Color.white.opacity(0.05))) }.buttonStyle(ScaleButtonStyle()) } }

struct ScaleButtonStyle: ButtonStyle { func makeBody(configuration: Configuration) -> some View { configuration.label.scaleEffect(configuration.isPressed ? 0.96 : 1).animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed) } }