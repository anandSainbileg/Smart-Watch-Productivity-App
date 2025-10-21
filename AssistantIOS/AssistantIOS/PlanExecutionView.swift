import SwiftUI

struct PlanExecutionView: View {
    let subtasks: [Subtask]
    @State private var currentTaskIndex = 0
    @State private var remainingTime: TimeInterval = 0
    @State private var timerRunning = false
    @State private var timer: Timer? = nil

    var body: some View {
        VStack(spacing: 20) {
            if currentTaskIndex < subtasks.count {
                let task = subtasks[currentTaskIndex]
                // Display the short title from the new property
                Text(task.title)
                    .font(.title2)
                    .padding()
                
                Text("Remaining Time: \(Int(remainingTime)) seconds")
                    .font(.headline)
                
                HStack {
                    Button(timerRunning ? "Extend Timer" : "Start Task") {
                        if timerRunning {
                            remainingTime += 5 * 6  // Extend by 5 minutes
                        } else {
                            startTask(task)
                        }
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    
                    Button("Complete Task") {
                        completeTask()
                    }
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            } else {
                VStack {
                    Text("All tasks completed!")
                        .font(.title)
                        .padding()
                    
                    Button("Reset") {
                        resetTasks()
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
        }
        .padding()
    }
    
    func startTask(_ task: Subtask) {
        remainingTime = task.duration
        timerRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 0 {
                remainingTime -= 1
            } else {
                timer?.invalidate()
                timerRunning = false
            }
        }
    }
    
    func completeTask() {
        timer?.invalidate()
        timerRunning = false
        currentTaskIndex += 1
        remainingTime = 0
    }
    
    func resetTasks() {
        currentTaskIndex = 0
        remainingTime = 0
        timerRunning = false
    }
}

struct PlanExecutionView_Previews: PreviewProvider {
    static var previews: some View {
        // Updated preview with required parameters "title" and "guide"
        PlanExecutionView(subtasks: [
            Subtask(title: "Review data structures", guide: "Go over arrays, lists, trees, and graphs.", duration: 30 * 60, isBreak: false),
            Subtask(title: "Take a break", guide: "Stand up and stretch for a few minutes.", duration: 10 * 60, isBreak: true),
            Subtask(title: "Practice coding problems", guide: "Solve three algorithm problems.", duration: 45 * 60, isBreak: false)
        ])
    }
}
