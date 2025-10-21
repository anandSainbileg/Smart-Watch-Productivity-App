import SwiftUI

struct AnalyticsView: View {
    @ObservedObject var analytics = SessionAnalyticsManager.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text("📊 Task Analytics")
                    .font(.headline)
                    .padding(.top, 5)

                VStack(spacing: 5) {
                    statRow(icon: "checkmark.circle.fill", label: "Tasks Completed", value: "\(analytics.totalCompletedTasks)")
                    statRow(icon: "clock.fill", label: "Total Time", value: formatTime(analytics.totalTimeSpent))
                    statRow(icon: "timer", label: "Avg Time per Task", value: formatTime(analytics.averageTime))
                }
                .padding(.horizontal, 8)
            }
            .padding(.top, 5)
        }
    }

    // Helper function for formatting time
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return "\(minutes)m \(seconds)s"
    }
    
    // Reusable Stat Row Component
    func statRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.green)
                .frame(width: 20)
            
            Text(label)
                .font(.footnote)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .bold()
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 10)
    }
}

struct AnalyticsView_Previews: PreviewProvider {
    static var previews: some View {
        AnalyticsView()
    }
}
