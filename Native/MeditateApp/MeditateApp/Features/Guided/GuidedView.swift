import SwiftUI

struct GuidedView: View {
    @EnvironmentObject var state: AppState
    @State private var selectedCategory = "All"
    
    let sessions = [
        GuidedSession(title: "Deep Sleep Journey", category: "Sleep", duration: 1200, teacher: "Sarah", color: Color(hex: "ce93d8"), icon: "moon.fill", desc: "Progressive relaxation for restful sleep"),
        GuidedSession(title: "Ocean Sleep Story", category: "Sleep", duration: 1500, teacher: "James", color: Color(hex: "64b5f6"), icon: "waveform.path.ecg", desc: "Gentle waves guide you to sleep"),
        GuidedSession(title: "Body Scan for Sleep", category: "Sleep", duration: 1800, teacher: "Maya", color: Color(hex: "81c784"), icon: "sparkles", desc: "Release tension from head to toe"),
        GuidedSession(title: "Anxiety Relief", category: "Anxiety", duration: 600, teacher: "Sarah", color: Color(hex: "ffb74d"), icon: "heart.fill", desc: "Calm racing thoughts in 10 minutes"),
        GuidedSession(title: "Grounding Practice", category: "Anxiety", duration: 900, teacher: "James", color: Color(hex: "81c784"), icon: "mountain.2.fill", desc: "Return to the present moment"),
        GuidedSession(title: "Breathing for Calm", category: "Anxiety", duration: 480, teacher: "Maya", color: Color(hex: "64b5f6"), icon: "wind", desc: "Activate relaxation response"),
        GuidedSession(title: "Morning Focus", category: "Focus", duration: 600, teacher: "Sarah", color: Color(hex: "ffb74d"), icon: "sunrise.fill", desc: "Set intention for a productive day"),
        GuidedSession(title: "Deep Work Primer", category: "Focus", duration: 900, teacher: "James", color: Color(hex: "ce93d8"), icon: "target", desc: "Enter flow state before working"),
        GuidedSession(title: "Reset & Refocus", category: "Focus", duration: 300, teacher: "Maya", color: Color(hex: "64b5f6"), icon: "arrow.clockwise", desc: "Quick reset between tasks"),
        GuidedSession(title: "Wake Up Gently", category: "Morning", duration: 300, teacher: "Sarah", color: Color(hex: "ffb74d"), icon: "sun.max.fill", desc: "Start your day with presence"),
        GuidedSession(title: "Morning Gratitude", category: "Morning", duration: 600, teacher: "James", color: Color(hex: "81c784"), icon: "heart.fill", desc: "Cultivate appreciation"),
        GuidedSession(title: "Full Body Scan", category: "Body", duration: 1200, teacher: "Sarah", color: Color(hex: "ce93d8"), icon: "figure.mind.and.body", desc: "Deep relaxation from head to toe")
    ]
    
    var filteredSessions: [GuidedSession] { if selectedCategory == "All" { return sessions }; return sessions.filter { $0.category == selectedCategory } }
    
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 24) {
            ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 12) {
                ForEach(["All", "Sleep", "Anxiety", "Focus", "Morning", "Body"], id: \.self) { cat in
                    Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selectedCategory = cat } } label: { Text(cat).font(.system(size: 14, weight: .semibold)).foregroundColor(selectedCategory == cat ? .white : .white.opacity(0.5)).padding(.horizontal, 20).padding(.vertical, 10).background(Capsule().fill(selectedCategory == cat ? Color(hex: "64b5f6") : Color.white.opacity(0.05))) }.buttonStyle(ScaleButtonStyle())
                } }.padding(.horizontal, 24) }
            LazyVStack(spacing: 16) { ForEach(filteredSessions) { session in GuidedSessionCard(session: session) } }.padding(.horizontal, 24)
        }.padding(.vertical, 20) }
    }
    func formatDuration(_ seconds: Int) -> String { "\(seconds / 60) min" }
}

struct GuidedSession: Identifiable { let id = UUID(); let title: String; let category: String; let duration: Int; let teacher: String; let color: Color; let icon: String; let desc: String }

struct GuidedSessionCard: View {
    let session: GuidedSession
    var body: some View {
        HStack(spacing: 16) {
            ZStack { RoundedRectangle(cornerRadius: 16).fill(session.color).frame(width: 60, height: 60); Image(systemName: session.icon).font(.system(size: 26, weight: .medium)).foregroundColor(.white) }
            VStack(alignment: .leading, spacing: 4) { Text(session.title).font(.system(size: 16, weight: .semibold)).foregroundColor(.white).lineLimit(1); Text(session.desc).font(.system(size: 13)).foregroundColor(.white.opacity(0.5)).lineLimit(2); HStack(spacing: 12) { Label(formatDuration(session.duration), systemImage: "clock.fill"); Label(session.teacher, systemImage: "person.fill") }.font(.system(size: 11)).foregroundColor(.white.opacity(0.4)) }
            Spacer()
            Button { } label: { ZStack { Circle().fill(Color(hex: "64b5f6")).frame(width: 52, height: 52).shadow(color: Color(hex: "64b5f6").opacity(0.4), radius: 8, y: 4); Image(systemName: "play.fill").font(.system(size: 20, weight: .bold)).foregroundColor(.white).offset(x: 2) } }.buttonStyle(ScaleButtonStyle())
        }.padding(20).background(RoundedRectangle(cornerRadius: 20).fill(.ultraThinMaterial).overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.08), lineWidth: 1))).padding(.horizontal, 24)
    }
    func formatDuration(_ seconds: Int) -> String { "\(seconds / 60) min" }
}

struct ScaleButtonStyle: ButtonStyle { func makeBody(configuration: Configuration) -> some View { configuration.label.scaleEffect(configuration.isPressed ? 0.96 : 1).animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed) } }