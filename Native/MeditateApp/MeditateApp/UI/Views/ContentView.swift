import SwiftUI; import AVFoundation

struct ContentView: View {
    @EnvironmentObject var state: AppState; @EnvironmentObject var audioEngine: AudioEngine
    @EnvironmentObject var storeManager: StoreManager; @EnvironmentObject var healthKit: HealthKitManager
    @EnvironmentObject var cloudKit: CloudKitManager
    
    var body: some View {
        ZStack {
            AnimatedBackground().ignoresSafeArea()
            VStack(spacing: 0) {
                TabView(selection: $state.selectedTab) {
                    TimerView().tag(0); GuidedView().tag(1); BreathingView().tag(2); ProgressView().tag(3)
                }.tabViewStyle(.page(indexDisplayMode: .never))
                CustomTabBar(selectedTab: $state.selectedTab)
            }
        }.statusBarHidden(true)
    }
}

struct AnimatedBackground: View {
    @State private var animate = false
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "060b14"), Color(hex: "0a1628"), Color(hex: "0e1a2f"), Color(hex: "14203d")], startPoint: .topLeading, endPoint: .bottomTrailing)
            ForEach(0..<5) { i in
                Circle().fill(RadialGradient(colors: [Color(hex: "64b5f6").opacity(0.15), .clear], center: .center, startRadius: 0, endRadius: 200)).frame(width: 300, height: 300).blur(radius: 80).offset(x: animate ? CGFloat.random(in: -200...200) : CGFloat.random(in: -150...150), y: animate ? CGFloat.random(in: -300...300) : CGFloat.random(in: -250...250)).animation(.easeInOut(duration: Double.random(in: 8...15)).repeatForever(autoreverses: true).delay(Double(i) * 2), value: animate)
            }
            RadialGradient(colors: [.clear, Color.black.opacity(0.4)], center: .center, startRadius: 200, endRadius: 500)
        }.onAppear { animate = true }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let tabs = [(icon: "timer", label: "Timer"), (icon: "book.fill", label: "Guided"), (icon: "lungs.fill", label: "Breathe"), (icon: "chart.bar.fill", label: "Progress")]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<4) { index in
                Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selectedTab = index } } label: {
                    VStack(spacing: 4) { Image(systemName: tabs[index].icon).font(.system(size: 22, weight: selectedTab == index ? .semibold : .regular)).symbolEffect(.bounce, value: selectedTab == index); Text(tabs[index].label).font(.system(size: 10, weight: .medium)) }.foregroundColor(selectedTab == index ? Color(hex: "64b5f6") : .white.opacity(0.5)).frame(maxWidth: .infinity).padding(.vertical, 12).contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
        }.padding(.horizontal, 8).padding(.bottom, 8).background(RoundedRectangle(cornerRadius: 28).fill(.ultraThinMaterial).overlay(RoundedRectangle(cornerRadius: 28).stroke(Color.white.opacity(0.1), lineWidth: 1)).shadow(color: .black.opacity(0.3), radius: 20, y: -5)).padding(.horizontal, 16).padding(.bottom, 8)
    }
}