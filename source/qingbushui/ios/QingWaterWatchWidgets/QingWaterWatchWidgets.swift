import SwiftUI
import WidgetKit

@main
struct QingWaterWatchWidgets: WidgetBundle {
    var body: some Widget {
        QingWaterPercentWidget()
    }
}

struct PercentEntry: TimelineEntry {
    let date: Date
    let percent: Int
    let drankText: String
    let goalText: String
}

struct PercentProvider: TimelineProvider {
    func placeholder(in context: Context) -> PercentEntry {
        PercentEntry(date: Date(), percent: 42, drankText: "420", goalText: "1000")
    }

    func getSnapshot(in context: Context, completion: @escaping (PercentEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PercentEntry>) -> Void) {
        let entry = currentEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func currentEntry() -> PercentEntry {
        let defaults = UserDefaults(suiteName: "group.com.nightelf.qingbushui.watch") ?? .standard
        return PercentEntry(
            date: Date(),
            percent: defaults.integer(forKey: "percent"),
            drankText: defaults.string(forKey: "drank_text") ?? "0",
            goalText: defaults.string(forKey: "goal_text") ?? "0"
        )
    }
}

struct QingWaterPercentWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "QingWaterPercent", provider: PercentProvider()) { entry in
            PercentComplicationView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Qing Water")
        .description("Today's hydration progress")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryCorner,
            .accessoryInline,
            .accessoryRectangular,
        ])
    }
}

struct PercentComplicationView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    let entry: PercentEntry

    @ViewBuilder
    var body: some View {
        switch widgetFamily {
        case .accessoryCircular:
            Gauge(value: Double(min(entry.percent, 100)), in: 0...100) {
                Text("H2O")
            } currentValueLabel: {
                Text("\(min(entry.percent, 999))")
            }
            .gaugeStyle(.accessoryCircularCapacity)
        case .accessoryCorner:
            Text("\(min(entry.percent, 999))%")
                .font(.headline.weight(.bold))
                .widgetLabel {
                    Gauge(value: Double(min(entry.percent, 100)), in: 0...100) {
                        Text("Water")
                    }
                    .gaugeStyle(.accessoryLinearCapacity)
                }
        case .accessoryInline:
            Text("Water \(min(entry.percent, 999))%")
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("Qing Water")
                    .font(.headline)
                Text("\(min(entry.percent, 999))% · \(entry.drankText)/\(entry.goalText)")
                    .font(.caption)
                ProgressView(value: Double(min(entry.percent, 100)), total: 100)
            }
        default:
            Text("\(min(entry.percent, 999))%")
        }
    }
}
