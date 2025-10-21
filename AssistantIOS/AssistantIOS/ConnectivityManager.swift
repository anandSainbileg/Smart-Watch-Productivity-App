//#if os(iOS)
//import Foundation
//import WatchConnectivity
//
//class ConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
//    @available(iOS, deprecated: 13.0, message: "Not needed on iOS 13 and later")
//    func sessionDidBecomeInactive(_ session: WCSession) {
//        // No action needed.
//    }
//
//    @available(iOS, deprecated: 13.0, message: "Not needed on iOS 13 and later")
//    func sessionDidDeactivate(_ session: WCSession) {
//        WCSession.default.activate()
//    }
//
//    
//    static let shared = ConnectivityManager()
//    
//    private override init() {
//        super.init()
//        if WCSession.isSupported() {
//            let session = WCSession.default
//            session.delegate = self
//            session.activate()
//        }
//    }
//    
//    /// Sends conversation history as a JSON string.
//        func sendConversation(_ conversation: [ChatMessage]) {
//            let encoder = JSONEncoder()
//            if let data = try? encoder.encode(conversation),
//               let jsonString = String(data: data, encoding: .utf8) {
//                let message = ["conversation": jsonString]
//                if WCSession.default.activationState == .activated {
//                    WCSession.default.sendMessage(message, replyHandler: nil) { error in
//                        print("iOS: Error sending conversation to watch: \(error.localizedDescription)")
//                    }
//                } else {
//                    print("iOS: WCSession is not activated yet.")
//                }
//            }
//        }
//        
//        /// Sends the plan (subtasks) as a JSON string.
//        func sendPlan(_ plan: [Subtask]) {
//            let encoder = JSONEncoder()
//            do {
//                let data = try encoder.encode(plan)
//                if let jsonString = String(data: data, encoding: .utf8) {
//                    print("iOS: Sending plan JSON: \(jsonString)")
//                    let message = ["plan": jsonString]
//                    if WCSession.default.activationState == .activated {
//                        WCSession.default.sendMessage(message, replyHandler: nil) { error in
//                            print("iOS: Error sending plan to watch: \(error.localizedDescription)")
//                        }
//                    } else {
//                        print("iOS: WCSession is not activated yet.")
//                    }
//                }
//            } catch {
//                print("iOS: Error encoding plan: \(error.localizedDescription)")
//            }
//        }
//        
//        // MARK: - WCSessionDelegate Methods
//        
//        func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
//            print("iOS: Received message: \(message)")
//            
//            // Handle incoming task message from watch.
//            if let task = message["task"] as? String, let duration = message["duration"] as? Int {
//                print("iOS: Received task from watch: '\(task)' with duration: \(duration) minutes")
//                
//                // Create a fresh ChatbotAPI instance for plan generation.
//                let freshChatbotAPI = ChatbotAPI()
//                let systemPrompt = "You are a productivity chatbot assistant specialized in productivity planning. When given a task, generate a plan for it as a JSON array of subtasks. Each object should have keys: duration (number in minutes), title (a short title for the subtask), guide (detailed instructions for completing the subtask), and isBreak (boolean). Respond with ONLY the JSON array and no extra text."
//                freshChatbotAPI.conversation = [
//                    ChatMessage(role: "system", content: systemPrompt),
//                    ChatMessage(role: "user", content: task)
//                ]
//                
//                // Build a planning prompt that includes the user-provided duration.
//                let planningPromptText = """
//                I want to \(task) in \(duration) minutes. Please break this task into subtasks and return a JSON array where each object has the following keys:
//                - duration: number (duration in minutes allocated for each subtask)
//                - title: string (a short title for the subtask)
//                - guide: string (detailed instructions for completing the subtask)
//                - isBreak: boolean
//                """
//                
//                freshChatbotAPI.sendMessage(planningPromptText, appendToConversation: false) { result in
//                    DispatchQueue.main.async {
//                        switch result {
//                        case .success(let planText):
//                            print("iOS: Generated plan: \(planText)")
//                            if let parsedTasks = parsePlanJSON(from: planText) {
//                                self.sendPlan(parsedTasks)
//                                print("iOS: Plan parsed and sent to watch.")
//                            } else {
//                                print("iOS: Failed to parse JSON plan from the task input.")
//                            }
//                        case .failure(let error):
//                            print("iOS: Error generating plan: \(error.localizedDescription)")
//                        }
//                    }
//                }
//                
//                // Reset conversation history to contain only the original user input.
//                let conversationToSend = [ChatMessage(role: "user", content: task)]
//                sendConversation(conversationToSend)
//            }
//        }
//    
//        func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
//            print("iOS: WCSession activated with state: \(activationState)")
//            if let error = error {
//                print("iOS: WCSession activation error: \(error.localizedDescription)")
//            }
//        }
//    }
//    #endif
#if os(iOS)
import Foundation
import WatchConnectivity

class ConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
    @available(iOS, deprecated: 13.0, message: "Not needed on iOS 13 and later")
    func sessionDidBecomeInactive(_ session: WCSession) {
        // No action needed.
    }
    
    @available(iOS, deprecated: 13.0, message: "Not needed on iOS 13 and later")
    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }
    
    static let shared = ConnectivityManager()
    
    private override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
            print("iOS: WCSession activated (init)")
        }
    }
    
    /// Sends conversation history as a JSON string.
    func sendConversation(_ conversation: [ChatMessage]) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(conversation),
           let jsonString = String(data: data, encoding: .utf8) {
            let message = ["conversation": jsonString]
            if WCSession.default.activationState == .activated {
                WCSession.default.sendMessage(message, replyHandler: nil) { error in
                    print("iOS: Error sending conversation to watch: \(error.localizedDescription)")
                }
            } else {
                print("iOS: WCSession is not activated yet.")
            }
        }
    }
    
    /// Sends the plan (subtasks) as a JSON string.
    func sendPlan(_ plan: [Subtask]) {
        let encoder = JSONEncoder()
        do {
            let data = try encoder.encode(plan)
            if let jsonString = String(data: data, encoding: .utf8) {
                print("iOS: Sending plan JSON: \(jsonString)")
                let message = ["plan": jsonString]
                if WCSession.default.activationState == .activated {
                    WCSession.default.sendMessage(message, replyHandler: nil) { error in
                        print("iOS: Error sending plan to watch: \(error.localizedDescription)")
                    }
                } else {
                    print("iOS: WCSession is not activated yet.")
                }
            }
        } catch {
            print("iOS: Error encoding plan: \(error.localizedDescription)")
        }
    }
    
    // MARK: - WCSessionDelegate Methods
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("iOS: Received message: \(message)")
        
        // Handle incoming task message from watch.
        if let task = message["task"] as? String, let duration = message["duration"] as? Int {
            print("iOS: Received task from watch: '\(task)' with duration: \(duration) minutes")
            
            // Create a fresh ChatbotAPI instance for plan generation.
            let freshChatbotAPI = ChatbotAPI()
            let systemPrompt = "You are a productivity chatbot assistant specialized in productivity planning. When given a task, generate a plan for it as a JSON array of subtasks. Each object should have keys: duration (number in minutes), title (a short title for the subtask), guide (detailed instructions for completing the subtask), and isBreak (boolean). Respond with ONLY the JSON array and no extra text."
            freshChatbotAPI.conversation = [
                ChatMessage(role: "system", content: systemPrompt),
                ChatMessage(role: "user", content: task)
            ]
            
            // Build a planning prompt that includes the user-provided duration.
            let planningPromptText = """
            I want to \(task) in \(duration) minutes. Please break this task into subtasks and return a JSON array where each object has the following keys:
            - duration: number (duration in minutes allocated for each subtask)
            - title: string (a short title for the subtask)
            - guide: string (detailed instructions for completing the subtask)
            - isBreak: boolean
            """
            
            freshChatbotAPI.sendMessage(planningPromptText, appendToConversation: false) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let planText):
                        print("iOS: Generated plan: \(planText)")
                        if let parsedTasks = parsePlanJSON(from: planText, targetDuration: duration) {
                            self.sendPlan(parsedTasks)
                            print("iOS: Plan parsed and sent to watch.")
                        } else {
                            print("iOS: Failed to parse JSON plan from the task input.")
                            let errorMessage = ChatMessage(role: "assistant", content: "Sorry, I couldn't generate a valid plan. Please try again.")
                            // Instead of self.conversation.append(errorMessage), we send a conversation array with the error message.
                            self.sendConversation([errorMessage])
                        }
                    case .failure(let error):
                        print("iOS: Error generating plan: \(error.localizedDescription)")
                    }
                }
            }
            
            let conversationToSend = [ChatMessage(role: "user", content: task)]
            sendConversation(conversationToSend)
        }
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("iOS: WCSession activated with state: \(activationState)")
        if let error = error {
            print("iOS: WCSession activation error: \(error.localizedDescription)")
        }
    }
}
#endif
