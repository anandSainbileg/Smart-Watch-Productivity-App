//import Foundation
//import WatchConnectivity
//
//class WatchConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
//    @Published var conversation: [ChatMessage] = []
//    @Published var planSubtasks: [Subtask] = []
//    @Published var lastSentTask: String? = nil
//    
//    override init() {
//        super.init()
//        if WCSession.isSupported() {
//            let session = WCSession.default
//            session.delegate = self
//            session.activate()
//        }
//    }
//    
//    
//    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
//        print("Watch: Received message: \(message)")
//        
//        // Update conversation if available.
//        if let conversationJSON = message["conversation"] as? String,
//           let data = conversationJSON.data(using: .utf8) {
//            let decoder = JSONDecoder()
//            if let conv = try? decoder.decode([ChatMessage].self, from: data) {
//                DispatchQueue.main.async {
//                    self.conversation = conv
//                }
//            }
//        }
//        if let planJSON = message["plan"] as? String {
//            print("Watch: Received plan JSON: \(planJSON)")
//            if let tasks = parsePlanJSON(from: planJSON) {
//                DispatchQueue.main.async {
//                    self.planSubtasks = tasks
//                    // Build a summary from the tasks.
//                    var planText = "Plan Summary:\n\n"
//                    for task in tasks {
//                        planText += "Title: \(task.title)\nGuide: \(task.guide)\n\n"
//                    }
//                    let planMessage = ChatMessage(role: "plan", content: planText)
//                    self.conversation.append(planMessage)
//                    print("Watch: Decoded plan subtasks: \(tasks)")
//                }
//            } else {
//                print("Watch: Failed to decode plan JSON")
//            }
//        }
//    }
//    
//    // New: Send the recorded task and duration from watch to iOS.
//    func sendTask(_ task: String, duration: Int) {
//        let message = ["task": task, "duration": duration] as [String : Any]
//        if WCSession.default.activationState == .activated {
//            WCSession.default.sendMessage(message, replyHandler: nil) { error in
//                print("Watch: Error sending task to iOS: \(error.localizedDescription)")
//            }
//            DispatchQueue.main.async {
//                self.lastSentTask = task
//                print("Watch: Task '\(task)' with duration \(duration) stored as lastSentTask")
//            }
//        } else {
//            print("Watch: WCSession is not activated yet.")
//        }
//    }
//    
//    // WCSessionDelegate required methods.
//    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
//        print("Watch: WCSession activated with state: \(activationState)")
//        if let error = error {
//            print("Watch: Activation error: \(error.localizedDescription)")
//        }
//    }
//    
//    func sessionReachabilityDidChange(_ session: WCSession) {
//        
//    }
//}
import Foundation
import WatchConnectivity

class WatchConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
    @Published var conversation: [ChatMessage] = []
    @Published var planSubtasks: [Subtask] = []
    @Published var lastSentTask: String? = nil
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    func sendTask(_ task: String, duration: Int) {
        let message = ["task": task, "duration": duration] as [String : Any]
        if WCSession.default.activationState == .activated {
            WCSession.default.sendMessage(message, replyHandler: nil) { error in
                print("Watch: Error sending task to iOS: \(error.localizedDescription)")
            }
            DispatchQueue.main.async {
                self.lastSentTask = task
                print("Watch: Task '\(task)' with duration \(duration) stored as lastSentTask")
            }
        } else {
            print("Watch: WCSession is not activated yet.")
        }
    }
    
    func sendUserMessage(_ messageText: String) {
        let message = ["userMessage": messageText]
        if WCSession.default.activationState == .activated {
            WCSession.default.sendMessage(message, replyHandler: nil) { error in
                print("Watch: Error sending user message: \(error.localizedDescription)")
            }
            DispatchQueue.main.async {
                self.conversation.append(ChatMessage(role: "user", content: messageText))
            }
        } else {
            print("Watch: WCSession is not activated yet.")
        }
    }
    
    // WCSessionDelegate Methods
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("Watch: Received message: \(message)")
        
        if let conversationJSON = message["conversation"] as? String,
           let data = conversationJSON.data(using: .utf8) {
            let decoder = JSONDecoder()
            if let conv = try? decoder.decode([ChatMessage].self, from: data) {
                DispatchQueue.main.async {
                    self.conversation = conv
                }
            }
        }
        
        if let planJSON = message["plan"] as? String {
            print("Watch: Received plan JSON: \(planJSON)")
            if let tasks = parsePlanJSON(from: planJSON) {
                DispatchQueue.main.async {
                    self.planSubtasks = tasks
                    var planText = "Plan Summary:\n\n"
                    for task in tasks {
                        planText += "Title: \(task.title)\nGuide: \(task.guide)\n\n"
                    }
                    let planMessage = ChatMessage(role: "plan", content: planText)
                    self.conversation.append(planMessage)
                    print("Watch: Decoded plan subtasks: \(tasks)")
                }
            } else {
                print("Watch: Failed to decode plan JSON")
            }
        }
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("Watch: WCSession activated with state: \(activationState)")
        if let error = error {
            print("Watch: Activation error: \(error.localizedDescription)")
        }
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        // Optionally handle reachability changes.
    }
}
