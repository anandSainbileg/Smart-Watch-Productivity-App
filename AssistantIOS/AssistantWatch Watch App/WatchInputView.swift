import SwiftUI
import WatchKit
import WatchConnectivity

struct WatchInputView: View {
    @EnvironmentObject var connectivityManager: WatchConnectivityManager

    @State private var recordedText: String = "Tap to record your task"
    @State private var showSetDurationSheet = false
    @State private var showConversationSheet = false

    var body: some View {
        VStack(spacing: 10) {
            Text("🎙️ Task Input")
                .font(.headline)
                .padding(.top)

            Text(recordedText)
                .multilineTextAlignment(.center)
                .font(.footnote)
                .padding(.horizontal)

            Button(action: presentDictation) {
                Label("Record Task", systemImage: "mic.fill")
                    .frame(maxWidth: .infinity, minHeight: 35)
            }
            .foregroundColor(.blue)

            if recordedText != "Tap to record your task" && recordedText != "No input received." {
                Button("Set Duration") {
                    showSetDurationSheet = true
                }
                .foregroundColor(.green)
            }
        }
        .padding()
        .sheet(isPresented: $showSetDurationSheet) {
            SetDurationView(
                recordedTask: recordedText,
                onCompletion: {
                    showSetDurationSheet = false
                    showConversationSheet = true
                }
            )
            .environmentObject(connectivityManager)
        }
        .sheet(isPresented: $showConversationSheet) {
            WatchConversationView()
                .environmentObject(connectivityManager)
        }
    }

    func presentDictation() {
        WKExtension.shared().visibleInterfaceController?.presentTextInputController(
            withSuggestions: [
                "I want to study for my meta interview",
                "I want to work on my project"
            ],
            allowedInputMode: .plain
        ) { result in
            if let result = result, let firstResult = result.first as? String {
                DispatchQueue.main.async {
                    recordedText = firstResult
                    print("Watch: Recorded task -> \(firstResult)")
                }
            } else {
                DispatchQueue.main.async {
                    recordedText = "No input received."
                }
            }
        }
    }
}

struct WatchInputView_Previews: PreviewProvider {
    static var previews: some View {
        WatchInputView().environmentObject(WatchConnectivityManager())
    }
}
