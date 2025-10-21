import SwiftUI

struct ContentView: View {
    @StateObject var connectivityManager = WatchConnectivityManager()
    
    var body: some View {
        // If you want a NavigationView for the rest of your watch UI, keep it.
        NavigationView {
            WatchInputView()
                .environmentObject(connectivityManager)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
