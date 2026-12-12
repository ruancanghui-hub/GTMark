import Foundation
import WatchConnectivity
import WidgetKit

/// Receives hydration snapshot from the iPhone and sends quick-add intents.
@MainActor
final class WatchSessionModel: NSObject, ObservableObject {
    static let shared = WatchSessionModel()
    static let defaultsSuite = "group.com.nightelf.qingbushui.watch"

    @Published var percent: Int = 0
    @Published var drankText: String = "0"
    @Published var goalText: String = "0"
    @Published var title: String = "Qing Water"
    @Published var subtitle: String = "Today's progress"
    @Published var reachable: Bool = false
    @Published var statusMessage: String?

    private override init() {
        super.init()
        if let saved = Self.loadSnapshot() {
            apply(context: saved)
        }
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func apply(context: [String: Any]) {
        if let value = context["percent"] as? Int {
            percent = value
        } else if let value = context["percent"] as? NSNumber {
            percent = value.intValue
        }
        drankText = context["drank_text"] as? String ?? drankText
        goalText = context["goal_text"] as? String ?? goalText
        title = context["title"] as? String ?? title
        subtitle = context["subtitle"] as? String ?? subtitle
        Self.persistSnapshot(
            percent: percent,
            drankText: drankText,
            goalText: goalText,
            title: title,
            subtitle: subtitle
        )
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func persistSnapshot(
        percent: Int,
        drankText: String,
        goalText: String,
        title: String,
        subtitle: String
    ) {
        let defaults = UserDefaults(suiteName: defaultsSuite) ?? .standard
        defaults.set(percent, forKey: "percent")
        defaults.set(drankText, forKey: "drank_text")
        defaults.set(goalText, forKey: "goal_text")
        defaults.set(title, forKey: "title")
        defaults.set(subtitle, forKey: "subtitle")
    }

    static func loadSnapshot() -> [String: Any]? {
        let defaults = UserDefaults(suiteName: defaultsSuite) ?? .standard
        guard defaults.object(forKey: "percent") != nil else { return nil }
        return [
            "percent": defaults.integer(forKey: "percent"),
            "drank_text": defaults.string(forKey: "drank_text") ?? "0",
            "goal_text": defaults.string(forKey: "goal_text") ?? "0",
            "title": defaults.string(forKey: "title") ?? "Qing Water",
            "subtitle": defaults.string(forKey: "subtitle") ?? "Today's progress",
        ]
    }

    func addIntake(volumeMl: Int) {
        guard WCSession.isSupported() else {
            statusMessage = "WatchConnectivity unavailable"
            return
        }
        let session = WCSession.default
        let payload: [String: Any] = [
            "action": "addIntake",
            "volume_ml": volumeMl,
            "drink_type": "water",
        ]

        if session.isReachable {
            statusMessage = "Logging…"
            session.sendMessage(payload, replyHandler: { [weak self] reply in
                Task { @MainActor in
                    let ok = (reply["ok"] as? Bool) ?? false
                    self?.statusMessage = ok ? "Logged +\(volumeMl) ml" : "Phone declined"
                    if let context = reply["context"] as? [String: Any] {
                        self?.apply(context: context)
                    }
                }
            }, errorHandler: { [weak self] error in
                Task { @MainActor in
                    self?.statusMessage = error.localizedDescription
                    self?.queueTransfer(payload)
                }
            })
        } else {
            queueTransfer(payload)
            statusMessage = "Queued for iPhone"
        }
    }

    private func queueTransfer(_ payload: [String: Any]) {
        guard WCSession.isSupported() else { return }
        WCSession.default.transferUserInfo(payload)
    }
}

extension WatchSessionModel: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        Task { @MainActor in
            reachable = session.isReachable
            apply(context: session.receivedApplicationContext)
            if session.receivedApplicationContext.isEmpty {
                apply(context: session.applicationContext)
            }
        }
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveApplicationContext applicationContext: [String: Any]
    ) {
        Task { @MainActor in
            apply(context: applicationContext)
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            reachable = session.isReachable
        }
    }
}
