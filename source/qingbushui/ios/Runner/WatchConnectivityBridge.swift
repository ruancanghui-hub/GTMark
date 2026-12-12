import Flutter
import Foundation
import WatchConnectivity

/// Pushes today's hydration snapshot from Flutter to the Watch app.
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
}
