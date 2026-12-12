import Flutter
import Foundation
import WatchConnectivity

/// Bidirectional WatchConnectivity bridge: hydration snapshot → Watch,
/// quick-add messages ← Watch.
final class WatchConnectivityBridge: NSObject, WCSessionDelegate {
    static let shared = WatchConnectivityBridge()
    static let channelName = "com.nightelf.qingbushui/watch"

    private var channel: FlutterMethodChannel?

    private override init() {
        super.init()
    }

    func attach(to messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
        channel?.setMethodCallHandler { [weak self] call, result in
            guard let self else {
                result(FlutterMethodNotImplemented)
                return
            }
            switch call.method {
            case "syncHydration":
                let args = call.arguments as? [String: Any] ?? [:]
                self.pushContext(args)
                result(true)
            case "isSupported":
                result(WCSession.isSupported())
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    private func pushContext(_ context: [String: Any]) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        do {
            try session.updateApplicationContext(context)
        } catch {
            NSLog("WatchConnectivity updateApplicationContext failed: \(error)")
        }
    }

    private func forwardAddIntake(_ message: [String: Any], replyHandler: (([String: Any]) -> Void)?) {
        guard let channel else {
            replyHandler?(["ok": false, "error": "no_channel"])
            return
        }
        channel.invokeMethod("onWatchAddIntake", arguments: message) { result in
            if let error = result as? FlutterError {
                replyHandler?(["ok": false, "error": error.message ?? "flutter_error"])
                return
            }
            if let map = result as? [String: Any] {
                replyHandler?(map)
                return
            }
            replyHandler?(["ok": true])
        }
    }

    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        if let error {
            NSLog("WatchConnectivity activation error: \(error)")
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}

    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {}

    func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any],
        replyHandler: @escaping ([String: Any]) -> Void
    ) {
        guard (message["action"] as? String) == "addIntake" else {
            replyHandler(["ok": false, "error": "unknown_action"])
            return
        }
        DispatchQueue.main.async {
            self.forwardAddIntake(message, replyHandler: replyHandler)
        }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard (message["action"] as? String) == "addIntake" else { return }
        DispatchQueue.main.async {
            self.forwardAddIntake(message, replyHandler: nil)
        }
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard (userInfo["action"] as? String) == "addIntake" else { return }
        DispatchQueue.main.async {
            self.forwardAddIntake(userInfo, replyHandler: nil)
        }
    }
}
