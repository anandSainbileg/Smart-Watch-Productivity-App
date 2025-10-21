import SwiftUI

struct CongratulatoryView: View {
    @State private var showMessage = false

    var body: some View {
        VStack {
            if showMessage {
                Text("Great job! You just earned 50 points!")
                    .font(.headline)
                    .padding()
                    .background(Color.green.opacity(0.8))
                    .cornerRadius(10)
                    .transition(.opacity)
                    .animation(.easeInOut, value: showMessage)
            }
        }
        .onAppear {
            withAnimation {
                showMessage = true
            }
            // Dismiss after 3 seconds.
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation {
                    showMessage = false
                }
            }
        }
    }
}

struct CongratulatoryView_Previews: PreviewProvider {
    static var previews: some View {
        CongratulatoryView()
    }
}
