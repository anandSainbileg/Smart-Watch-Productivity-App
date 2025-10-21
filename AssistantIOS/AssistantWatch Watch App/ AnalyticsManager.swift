import Foundation

struct AnalyticsManager {
    static var tasksCompleted: Int {
        get { UserDefaults.standard.integer(forKey: "tasksCompleted") }
        set { UserDefaults.standard.set(newValue, forKey: "tasksCompleted") }
    }
    
    static var totalStudyTime: Double {
        get { UserDefaults.standard.double(forKey: "totalStudyTime") }
        set { UserDefaults.standard.set(newValue, forKey: "totalStudyTime") }
    }
    
    static func logTaskCompletion(duration: TimeInterval) {
        tasksCompleted += 1
        totalStudyTime += duration
        print("Logged task. Total tasks: \(tasksCompleted), total time: \(totalStudyTime) seconds")
    }
    
    static func resetAnalytics() {
        tasksCompleted = 0
        totalStudyTime = 0
    }
}
