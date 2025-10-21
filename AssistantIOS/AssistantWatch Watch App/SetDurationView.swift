import SwiftUI
import WatchConnectivity

struct SetDurationView: View {
    let recordedTask: String
    let onCompletion: () -> Void
    
    @EnvironmentObject var connectivityManager: WatchConnectivityManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedHours = 0
    @State private var selectedMinutes = 0
    @State private var selectedSeconds = 0
    
    var body: some View {
        VStack(spacing: 10) { // Compact spacing
            Text("Set Duration")
                .font(.headline)
            

            
            // Pickers Row
            HStack {
                DurationPicker(label: "Hr", range: 0..<24, selection: $selectedHours)
                DurationPicker(label: "Min", range: 0..<60, selection: $selectedMinutes)
                DurationPicker(label: "Sec", range: 0..<60, selection: $selectedSeconds)
            }
            .frame(height: 60) // Ensures alignment
            
            // Send Button
            Button(action: sendTask) {
                Text("Send Task")
                    .bold()
                    .frame(maxWidth: .infinity, minHeight: 35)
                    .foregroundColor(.green)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 10)
        }
        .padding()
    }
    
    func sendTask() {
        let totalSeconds = (selectedHours * 3600) + (selectedMinutes * 60) + selectedSeconds
        let totalMinutes = totalSeconds / 60  // Convert to minutes
        connectivityManager.sendTask(recordedTask, duration: totalMinutes)
        print("Watch: Sent task -> \(recordedTask) with duration: \(totalSeconds) seconds (\(totalMinutes) minutes)")
        onCompletion() // Close view
    }
}

// Custom Compact Picker Component
struct DurationPicker: View {
    let label: String
    let range: Range<Int>
    @Binding var selection: Int

    var body: some View {
        VStack {
            Text(label)
                .font(.caption)
                .bold()
            Picker(label, selection: $selection) {
                ForEach(range, id: \.self) { value in
                    Text("\(value)").tag(value)
                }
            }
            .pickerStyle(WheelPickerStyle())
            .frame(width: 50, height: 45)
            .clipped()
        }
    }
}

struct SetDurationView_Previews: PreviewProvider {
    static var previews: some View {
        SetDurationView(recordedTask: "I want to make a brownie", onCompletion: {})
            .environmentObject(WatchConnectivityManager())
    }
}
