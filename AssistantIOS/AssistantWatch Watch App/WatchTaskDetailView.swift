import SwiftUI

struct WatchTaskDetailView: View {
    @Binding var subtasks: [Subtask]
    var taskIndex: Int

    @State private var remainingTime: TimeInterval = 0
    @State private var timerRunning = false
    @State private var timerPaused = false
    @State private var timer: Timer? = nil
    @State private var showGuideSheet = false
    @State private var showCongratulatory = false
    @State private var showSuccessAnimation = false
    @State private var elapsedTime: Double = 0

    @Environment(\.presentationMode) var presentationMode

    var formattedTime: String {
        let totalSeconds = Int(remainingTime)
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 10) {
                    if taskIndex < subtasks.count {
                        let task = subtasks[taskIndex]

                        Text(task.title)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 5)

                        Text("⏳ \(formattedTime)")
                            .font(.title2)
                            .bold()
                            .padding(.top, 5)

                        HStack(spacing: 10) {
                            if timerRunning {
                                ControlButton(title: "Pause", color: .yellow, action: pauseTimer)
                                ControlButton(title: "Extend", color: .orange, action: { remainingTime += 5 * 60 })
                            } else if timerPaused {
                                ControlButton(title: "Resume", color: .green, action: resumeTimer)
                                ControlButton(title: "Reset", color: .gray, action: { resetTimer(for: task) })
                            } else {
                                ControlButton(title: "Start", color: .green, action: { startTimer(for: task) })
                            }
                        }

                        HStack(spacing: 10) {
                            ControlButton(title: "Done", color: .blue, action: completeTask)
                            ControlButton(title: "Skip", color: .red, action: skipTask)
                        }

                        Button(action: { showGuideSheet = true }) {
                            Text("📖 Show Details")
                                .bold()
                                .frame(maxWidth: .infinity, minHeight: 35)
                        }
                        .foregroundColor(.purple)
                        .cornerRadius(8)
                        .padding(.horizontal, 10)
                        .sheet(isPresented: $showGuideSheet) {
                            ScrollView {
                                VStack {
                                    Text(task.guide)
                                        .padding()
                                    Button("Close") {
                                        showGuideSheet = false
                                    }
                                    .padding()
                                }
                            }
                        }
                    } else {
                        Text("Task not found")
                    }
                }
                .padding()
            }

            if showSuccessAnimation {
                VStack {
                    Spacer()
                    SuccessCheckmarkView()
                        .frame(width: 100, height: 100)
                        .transition(.scale)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                showSuccessAnimation = false
                            }
                        }
                    Spacer()
                }
                .background(Color.black.opacity(0.5).edgesIgnoringSafeArea(.all))
            }
        }
    }

    func startTimer(for task: Subtask) {
        remainingTime = max(0, task.duration)
        timerRunning = true
        timerPaused = false
        elapsedTime = 0

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 0 {
                remainingTime -= 1
                elapsedTime += 1
            } else {
                timer?.invalidate()
                timerRunning = false
                showCongratulatory = true
                GamificationManager.addPoints(50)
            }
        }
    }

    func pauseTimer() {
        timer?.invalidate()
        timerRunning = false
        timerPaused = true
    }

    func resumeTimer() {
        timerRunning = true
        timerPaused = false
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 0 {
                remainingTime -= 1
                elapsedTime += 1
            } else {
                timer?.invalidate()
                timerRunning = false
                showCongratulatory = true
                GamificationManager.addPoints(50)
            }
        }
    }

    func resetTimer(for task: Subtask) {
        timer?.invalidate()
        timerRunning = false
        timerPaused = false
        remainingTime = task.duration
        elapsedTime = 0
    }

    func completeTask() {
        timer?.invalidate()
        timerRunning = false
        SessionAnalyticsManager.shared.logTaskCompletion(time: elapsedTime)
        if taskIndex < subtasks.count {
            subtasks.remove(at: taskIndex)
        }
        showSuccessAnimation = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            presentationMode.wrappedValue.dismiss()
        }
    }

    func skipTask() {
        timer?.invalidate()
        timerRunning = false
        if taskIndex < subtasks.count {
            subtasks.remove(at: taskIndex)
        }
        presentationMode.wrappedValue.dismiss()
    }
}

struct ControlButton: View {
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .bold()
                .frame(width: 80, height: 40)
                .foregroundColor(color)
        }
    }
}

struct SuccessCheckmarkView: View {
    var body: some View {
        Image(systemName: "checkmark.circle.fill")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .foregroundColor(.green)
            .padding()
    }
}

struct WatchTaskDetailView_Previews: PreviewProvider {
    @State static var sampleTasks: [Subtask] = [
        Subtask(title: "Review data structures", guide: "Review arrays, lists, trees, and graphs.", duration: 30 * 60, isBreak: false),
        Subtask(title: "Take a break", guide: "Stand up and stretch for a few minutes.", duration: 10 * 60, isBreak: true)
    ]
    static var previews: some View {
        NavigationView {
            WatchTaskDetailView(subtasks: $sampleTasks, taskIndex: 0)
        }
    }
}
