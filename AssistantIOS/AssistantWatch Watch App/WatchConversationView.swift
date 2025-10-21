import SwiftUI

struct WatchConversationView: View {
    @EnvironmentObject var connectivityManager: WatchConnectivityManager
    
    // Instead of a NavigationLink, use a sheet to show the plan.
    @State private var showPlanSheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 8) { // Reduced spacing for a compact view
                Text("Conversation History")
                    .font(.headline)
                    .padding(.top, 5)

                // Display chat messages
                ForEach(connectivityManager.conversation, id: \.id) { message in
                    VStack(alignment: .leading, spacing: 5) {
                        if message.role == "user" {
                            UserMessageView(content: message.content)
                        } else if message.role == "assistant" {
                            AssistantMessageView(subtasks: connectivityManager.planSubtasks)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // "View Plan" button
                Button(action: { showPlanSheet = true }) {
                    Text("📄 View Plan")
                        .bold()
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity, minHeight: 35)
                }
                .padding(.horizontal, 10)
            }
            .padding(.horizontal, 5)
        }
        // Present the plan as a sheet
        .sheet(isPresented: $showPlanSheet) {
            WatchPlanExecutionView()
                .environmentObject(connectivityManager)
        }
    }
}

// Subviews for user & assistant messages
struct UserMessageView: View {
    let content: String
    var body: some View {
        Text("🗣️ You: \(content)")
            .bold()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 5)
            .foregroundColor(.blue)
    }
}

struct AssistantMessageView: View {
    let subtasks: [Subtask]
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("📝 Plan Summary")
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(subtasks, id: \.id) { subtask in
                VStack(alignment: .leading, spacing: 2) {
                    Text("• \(subtask.title)")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.primary) // Uses default system color for readability
                    Text(subtask.guide)
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .padding(.bottom, 2)
                }
            }
        }
        .padding(.vertical, 5)
    }
}

struct WatchConversationView_Previews: PreviewProvider {
    static var previews: some View {
        WatchConversationView()
            .environmentObject(WatchConnectivityManager())
    }
}
