import SwiftUI

struct TaskProgressView: View {
    let elapsedTime: Double  // in seconds
    let totalTime: Double    // in seconds

    var progress: Double {
        totalTime > 0 ? elapsedTime / totalTime : 0
    }

    var body: some View {
        VStack {
            ProgressView(value: progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle())
            Text("Progress: \(Int(progress * 100))%")
                .font(.footnote)
        }
        .padding()
    }
}
