import Foundation
import Combine

class SessionAnalyticsManager: ObservableObject {
    static let shared = SessionAnalyticsManager()
    
    @Published var completedTaskTimes: [TimeInterval] = []  // Time in seconds for each completed subtask
    
    var totalCompletedTasks: Int {
        completedTaskTimes.count
    }
    
    var totalTimeSpent: TimeInterval {
        completedTaskTimes.reduce(0, +)
    }
    
    var averageTime: TimeInterval {
        guard !completedTaskTimes.isEmpty else { return 0 }
        return totalTimeSpent / Double(totalCompletedTasks)
    }
    
    var maxTime: TimeInterval? {
        completedTaskTimes.max()
    }
    
    var minTime: TimeInterval? {
        completedTaskTimes.min()
    }
    
    func logTaskCompletion(time: TimeInterval) {
        completedTaskTimes.append(time)
    }
    
    func reset() {
        completedTaskTimes.removeAll()
    }
}
