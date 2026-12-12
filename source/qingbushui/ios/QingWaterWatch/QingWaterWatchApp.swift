import SwiftUI

@main
struct QingWaterWatchApp: App {
    @StateObject private var session = WatchSessionModel.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
        }
    }
}
