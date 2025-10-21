
import Foundation

func parsePlanJSON(from jsonString: String, targetDuration: Int? = nil) -> [Subtask]? {
    let data = Data(jsonString.utf8)
    let decoder = JSONDecoder()
    do {
        var tasks = try decoder.decode([Subtask].self, from: data)
        
        // Calculate total duration from the model (in minutes)
        let totalDuration = tasks.reduce(0) { $0 + $1.duration }
        print("Total duration from model: \(totalDuration) minutes, target: \(String(describing: targetDuration))")
        
        // If a target is provided and it's different, scale the durations.
        if let target = targetDuration, totalDuration > 0, Double(totalDuration) != Double(target) {
            let scaleFactor = Double(target) / Double(totalDuration)
            print("Scaling factor: \(scaleFactor)")
            tasks = tasks.map { task in
                var updatedTask = task
                updatedTask.duration = task.duration * scaleFactor
                return updatedTask
            }
        }
        
        // Convert each duration from minutes to seconds only on iOS.
        #if os(iOS)
        let conversionFactor: Double = 60
        #else
        let conversionFactor: Double = 1
        #endif
        
        tasks = tasks.map { task in
            var updatedTask = task
            updatedTask.duration = task.duration * conversionFactor
            return updatedTask
        }
        
        print("Decoded tasks after scaling: \(tasks)")
        return tasks
    } catch {
        print("JSON decoding error in parsePlanJSON: \(error.localizedDescription)")
        return nil
    }
}
