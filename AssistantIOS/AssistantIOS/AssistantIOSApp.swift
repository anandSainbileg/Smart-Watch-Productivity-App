import SwiftUI
#if os(iOS)
import WatchConnectivity
#endif

@main
struct AssistantIOSApp: App {
    @StateObject var connectivityManager = ConnectivityManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(connectivityManager)
                .onAppear {
                    #if os(iOS)
                    let session = WCSession.default
                    if session.activationState != .activated {
                        session.activate()
                        print("AssistantIOSApp: Activating WCSession")
                    } else {
                        print("AssistantIOSApp: WCSession already activated")
                    }
                    #endif
                }
        }
    }
}
