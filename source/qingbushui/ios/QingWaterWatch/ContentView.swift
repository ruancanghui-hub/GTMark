import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var session: WatchSessionModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(session.title)
                    .font(.headline.weight(.heavy))
                Text(session.subtitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text("\(min(session.percent, 999))%")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(Color(red: 0.15, green: 0.55, blue: 0.95))

                ProgressView(value: Double(min(session.percent, 100)), total: 100)
                    .tint(Color(red: 0.15, green: 0.55, blue: 0.95))

                Text("\(session.drankText) / \(session.goalText)")
                    .font(.caption.weight(.bold))

                Text(
                    session.reachable
                        ? "iPhone connected"
                        : "Open Qing Water on iPhone to refresh"
                )
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 8)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(WatchSessionModel.shared)
}
