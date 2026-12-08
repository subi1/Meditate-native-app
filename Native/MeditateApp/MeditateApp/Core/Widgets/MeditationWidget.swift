import WidgetKit; import SwiftUI

struct MeditationWidget: Widget {
    let kind = "MeditationWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in MeditationWidgetEntryView(entry: entry) }
        .configurationDisplayName("Meditate")
        .description("Quick access to meditation timer and stats")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryCircular])
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry { SimpleEntry(date: Date(), streak: 7, todayMinutes: 20, weeklyProgress: 0.6) }
    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) { completion(SimpleEntry(date: Date(), streak: 7, todayMinutes: 20, weeklyProgress: 0.6)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let currentDate = Date()
        let entry = SimpleEntry(date: currentDate, streak: UserDefaults(suiteName: "group.com.yourname.meditate")?.integer(forKey: "streak") ?? 0, todayMinutes: UserDefaults(suiteName: "group.com.yourname.meditate")?.integer(forKey: "todayMinutes") ?? 0, weeklyProgress: UserDefaults(suiteName: "group.com.yourname.meditate")?.double(forKey: "weeklyProgress") ?? 0.0)
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

struct SimpleEntry: TimelineEntry { let date: Date; let streak: Int; let todayMinutes: Int; let weeklyProgress: Double }

struct MeditationWidgetEntryView: View {
    @Environment(\.widgetFamily) var family; var entry: Provider.Entry
    var body: some View {
        switch family {
        case .systemSmall: SmallWidgetView(entry: entry)
        case .systemMedium: MediumWidgetView(entry: entry)
        case .systemLarge: LargeWidgetView(entry: entry)
        case .accessoryRectangular: AccessoryRectangularView(entry: entry)
        case .accessoryCircular: AccessoryCircularView(entry: entry)
        @unknown default: EmptyView()
        }
    }
}

struct SmallWidgetView: View {
    let entry: SimpleEntry
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "brain.head.profile").font(.system(size: 28)).foregroundColor(Color(hex: "64b5f6"))
            Text("\(entry.todayMinutes) min").font(.system(size: 24, weight: .bold, design: .rounded)).foregroundColor(.white)
            Text("Today").font(.caption).foregroundColor(.white.opacity(0.6))
            ZStack { Circle().stroke(Color.white.opacity(0.2), lineWidth: 4); Circle().trim(from: 0, to: entry.weeklyProgress).stroke(Color(hex: "64b5f6"), style: StrokeStyle(lineWidth: 4, lineCap: .round)).rotationEffect(.degrees(-90)) }.frame(width: 50, height: 50)
        }.padding().containerBackground(for: .widget) { LinearGradient(colors: [Color(hex: "060b14"), Color(hex: "0a1628")], startPoint: .topLeading, endPoint: .bottomTrailing) }
    }
}

struct MediumWidgetView: View {
    let entry: SimpleEntry
    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Today").font(.caption).foregroundColor(.white.opacity(0.6))
                Text("\(entry.todayMinutes) min").font(.system(size: 36, weight: .bold, design: .rounded)).foregroundColor(.white)
                Text("\(Int(entry.weeklyProgress * 100))% of weekly goal").font(.caption).foregroundColor(.white.opacity(0.5))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 8) {
                HStack(spacing: 4) { Image(systemName: "flame.fill").foregroundColor(Color(hex: "ffb74d")); Text("\(entry.streak)").font(.system(size: 28, weight: .bold, design: .rounded)).foregroundColor(.white); Text("day streak").font(.caption).foregroundColor(.white.opacity(0.5)) }
            }
        }.padding().containerBackground(for: .widget) { LinearGradient(colors: [Color(hex: "060b14"), Color(hex: "0a1628")], startPoint: .topLeading, endPoint: .bottomTrailing) }
    }
}

struct LargeWidgetView: View {
    let entry: SimpleEntry
    var body: some View {
        VStack(spacing: 16) {
            HStack { VStack(alignment: .leading, spacing: 4) { Text("Today's Progress").font(.caption).foregroundColor(.white.opacity(0.6)); Text("\(entry.todayMinutes) min").font(.system(size: 40, weight: .bold, design: .rounded)).foregroundColor(.white) }; Spacer(); VStack(alignment: .trailing, spacing: 4) { HStack(spacing: 4) { Image(systemName: "flame.fill").foregroundColor(Color(hex: "ffb74d")); Text("\(entry.streak)").font(.system(size: 28, weight: .bold, design: .rounded)) }; Text("day streak").font(.caption).foregroundColor(.white.opacity(0.5)) } }
            VStack(alignment: .leading, spacing: 8) { HStack { Text("Weekly Goal").font(.caption).foregroundColor(.white.opacity(0.6)); Spacer(); Text("\(Int(entry.weeklyProgress * 100))%").font(.caption).foregroundColor(Color(hex: "64b5f6")) }; ProgressView(value: entry.weeklyProgress).progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "64b5f6"))).scaleEffect(y: 2) }; Spacer()
        }.padding().containerBackground(for: .widget) { LinearGradient(colors: [Color(hex: "060b14"), Color(hex: "0a1628")], startPoint: .topLeading, endPoint: .bottomTrailing) }
    }
}

struct AccessoryRectangularView: View { let entry: SimpleEntry; var body: some View { VStack(alignment: .leading, spacing: 4) { Text("\(entry.todayMinutes) min today").font(.headline); Text("\(entry.streak) day streak").font(.caption) } } }
struct AccessoryCircularView: View { let entry: SimpleEntry; var body: some View { Gauge(value: entry.weeklyProgress) { Image(systemName: "brain.head.profile") } currentValueLabel: { Text("\(entry.todayMinutes)m") }.gaugeStyle(.accessoryCircular).tint(Color(hex: "64b5f6")) }

struct LockScreenWidget: Widget {
    let kind = "LockScreenWidget"
    var body: some WidgetConfiguration { StaticConfiguration(kind: kind, provider: Provider()) { entry in LockScreenWidgetView(entry: entry) }.configurationDisplayName("Meditate").description("Quick meditation timer for Lock Screen").supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline]) }
}
struct LockScreenWidgetView: View {
    var entry: Provider.Entry; @Environment(\.widgetFamily) var family
    var body: some View {
        switch family {
        case .accessoryCircular: Gauge(value: entry.weeklyProgress) { Image(systemName: "brain.head.profile") } currentValueLabel: { Text("\(entry.todayMinutes)m") }.gaugeStyle(.accessoryCircular).tint(Color(hex: "64b5f6"))
        case .accessoryRectangular: VStack(alignment: .leading) { Text("\(entry.todayMinutes) min").font(.headline.bold()); Text("\(entry.streak) day streak").font(.caption) }
        case .accessoryInline: Label("\(entry.todayMinutes) min • \(entry.streak) day streak", systemImage: "brain.head.profile")
        default: EmptyView()
        }
    }
}