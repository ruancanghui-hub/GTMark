import Foundation
import WatchConnectivity

/// Receives hydration snapshot from the iPhone via WatchConnectivity.
@MainActor
final class WatchSessionModel: NSObject, ObservableObject {
    static let shared = WatchSessionModel()

    @Published var percent: Int = 0
    @Published var drankText: String = "0"
    @Published var goalText: String = "0"
    @Published var title: String = "Qing Water"
    @Published var subtitle: String = "Today's progress"
    @Published var reachable: Bool = false

    private override init() {
        super.init()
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
