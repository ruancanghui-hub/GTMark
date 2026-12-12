import WidgetKit
import SwiftUI

private let appGroupId = "group.com.nightelf.qingbushui"

struct QingWaterEntry: TimelineEntry {
    let date: Date
    let percent: Int
    let drankText: String
    let goalText: String
    let title: String
    let subtitle: String
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> QingWaterEntry {
        QingWaterEntry(
            date: Date(),
            percent: 42,
            drankText: "1.0",
            goalText: "2.0",
            title: "Qing Water",
            subtitle: "Today's progress"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (QingWaterEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QingWaterEntry>) -> Void) {
        let entry = loadEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> QingWaterEntry {
        let defaults = UserDefaults(suiteName: appGroupId)
        let percent = defaults?.integer(forKey: "percent") ?? 0
        let drankText = defaults?.string(forKey: "drank_text") ?? "0"
        let goalText = defaults?.string(forKey: "goal_text") ?? "0"
        let title = defaults?.string(forKey: "title") ?? "Qing Water"
        let subtitle = defaults?.string(forKey: "subtitle") ?? "Today's progress"
        return QingWaterEntry(
            date: Date(),
            percent: percent,
            drankText: drankText,
            goalText: goalText,
            title: title,
            subtitle: subtitle
        )
    }
}

struct QingWaterWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.title)
                .font(.headline.weight(.heavy))
                .foregroundStyle(.white)
            Text(entry.subtitle)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.85))
            Spacer(minLength: 4)
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("\(min(entry.percent, 999))%")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
            }
            Text("\(entry.drankText) / \(entry.goalText)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.9))
            ProgressView(value: Double(min(entry.percent, 100)), total: 100)
                .tint(.white)
        }
        .padding(4)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [
                    Color(red: 0.18, green: 0.62, blue: 0.95),
                    Color(red: 0.05, green: 0.40, blue: 0.78)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

struct QingWaterWidget: Widget {
    let kind: String = "QingWaterWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            QingWaterWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Qing Water")
        .description("Track today's hydration progress.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct QingWaterWidgetBundle: WidgetBundle {
    var body: some Widget {
        QingWaterWidget()
    }
}
