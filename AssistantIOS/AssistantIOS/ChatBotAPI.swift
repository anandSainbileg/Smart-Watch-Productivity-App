import SwiftUI
#if os(iOS)
import Speech
import AVFoundation
#endif

// MARK: - Chatbot API with Conversation History
class ChatbotAPI: ObservableObject {
    private let apiKey = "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"  // Replace with your actual API key
    
    @Published var conversation: [ChatMessage] = [
        ChatMessage(
            role: "system",
            content: """
            You are a productivity chatbot assistant specialized in productivity planning. When given a task, generate a plan as a JSON array of subtasks with the following keys: 
              - duration: number (in minutes)
              - title: string (a short title for the subtask)
              - guide: string (detailed instructions for completing the subtask)
              - isBreak: boolean
              
            IMPORTANT: If the user asks for instructions or information related to harmful, illegal, or dangerous activities (e.g., bomb making, murder, etc.), respond with: "I'm sorry, I cannot help with that." Do not generate any plan.
            
            Your output must be either the JSON array (if the request is safe) or the refusal message EXACTLY as above. Do not include any extra text.
            """
        )
    ]
    
    // MARK: Moderation Functions
    
    /// Calls the OpenAI Moderation API to check if the provided text is safe.
    func moderateText(_ text: String, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "https://api.openai.com/v1/moderations") else {
            completion(false)
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let payload: [String: Any] = [
            "input": text,
            "model": "omni-moderation-latest"
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
        } catch {
            print("Error encoding moderation payload: \(error)")
            completion(false)
            return
        }
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Moderation API error: \(error)")
                completion(false)
                return
            }
            guard let data = data else {
                completion(false)
                return
            }
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let results = json["results"] as? [[String: Any]],
                   let firstResult = results.first,
                   let flagged = firstResult["flagged"] as? Bool {
                    // If flagged is true, the text is unsafe.
                    completion(!flagged)
                    return
                } else {
                    completion(true)
                    return
                }
            } catch {
                print("Error parsing moderation response: \(error)")
                completion(false)
                return
            }
        }
        task.resume()
    }
    
    /// Moderates the AI-generated response.
    func moderateResponse(_ response: String, completion: @escaping (Bool) -> Void) {
        // Use the same moderation endpoint as for input moderation.
        moderateText(response, completion: completion)
    }
    
    // MARK: - Send Message Function
    
    /// Sends a message to the OpenAI Chat API after moderating both the input and output.
    func sendMessage(_ message: String, appendToConversation: Bool = true, completion: @escaping (Result<String, Error>) -> Void) {
        // First moderate the user's input.
        moderateText(message) { safe in
            DispatchQueue.main.async {
                if !safe {
                    let refusal = "I'm sorry, I cannot help with that."
                    self.conversation.append(ChatMessage(role: "assistant", content: refusal))
                    ConnectivityManager.shared.sendConversation(self.conversation)
                    completion(.success(refusal))
                    return
                }
                
                if appendToConversation {
                    let userMessage = ChatMessage(role: "user", content: message)
                    self.conversation.append(userMessage)
                }
                
                guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else { return }
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("Bearer \(self.apiKey)", forHTTPHeaderField: "Authorization")
                
                let chatRequest = ChatRequest(model: "gpt-3.5-turbo", messages: self.conversation)
                
                do {
                    let jsonData = try JSONEncoder().encode(chatRequest)
                    request.httpBody = jsonData
                } catch {
                    completion(.failure(error))
                    return
                }
                
                let taskReq = URLSession.shared.dataTask(with: request) { data, response, error in
                    if let error = error {
                        completion(.failure(error))
                        return
                    }
                    guard let data = data else {
                        let err = NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data returned"])
                        completion(.failure(err))
                        return
                    }
                    
                    if let rawResponse = String(data: data, encoding: .utf8) {
                        print("Raw API response: \(rawResponse)")
                    }
                    
                    do {
                        let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)
                        if let responseMessage = chatResponse.choices.first?.message.content {
                            // Now moderate the AI's response.
                            self.moderateResponse(responseMessage) { safeResponse in
                                DispatchQueue.main.async {
                                    if safeResponse {
                                        let assistantMessage = ChatMessage(role: "assistant", content: responseMessage)
                                        self.conversation.append(assistantMessage)
                                        ConnectivityManager.shared.sendConversation(self.conversation)
                                        completion(.success(responseMessage))
                                    } else {
                                        let refusal = "I'm sorry, I cannot help with that."
                                        self.conversation.append(ChatMessage(role: "assistant", content: refusal))
                                        ConnectivityManager.shared.sendConversation(self.conversation)
                                        completion(.success(refusal))
                                    }
                                }
                            }
                        } else {
                            let err = NSError(domain: "No message returned", code: 0, userInfo: nil)
                            completion(.failure(err))
                        }
                    } catch {
                        completion(.failure(error))
                    }
                }
                taskReq.resume()
            }
        }
    }
    
    #if os(iOS)
    // MARK: - Speech Recognizer Manager (iOS Only)
    class SpeechRecognizer: ObservableObject {
        private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        private var recognitionTask: SFSpeechRecognitionTask?
        private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
        private let audioEngine = AVAudioEngine()
        
        @Published var recognizedText: String = ""
        @Published var isRecording: Bool = false
        
        func startRecording() {
            recognitionTask?.cancel()
            recognitionTask = nil
            
            let audioSession = AVAudioSession.sharedInstance()
            do {
                try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
                try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            } catch {
                print("Audio session error: \(error.localizedDescription)")
                return
            }
            
            recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
            guard let recognitionRequest = recognitionRequest else { return }
            recognitionRequest.shouldReportPartialResults = true
            
            let inputNode = audioEngine.inputNode
            
            recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { result, error in
                if let result = result {
                    DispatchQueue.main.async {
                        self.recognizedText = result.bestTranscription.formattedString
                    }
                }
                
                if error != nil || (result?.isFinal ?? false) {
                    self.audioEngine.stop()
                    inputNode.removeTap(onBus: 0)
                    self.recognitionRequest = nil
                    self.recognitionTask = nil
                    DispatchQueue.main.async {
                        self.isRecording = false
                    }
                }
            }
            
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, when in
                self.recognitionRequest?.append(buffer)
            }
            
            audioEngine.prepare()
            do {
                try audioEngine.start()
                DispatchQueue.main.async {
                    self.isRecording = true
                }
            } catch {
                print("Audio engine error: \(error.localizedDescription)")
            }
        }
        
        func stopRecording() {
            audioEngine.stop()
            recognitionRequest?.endAudio()
            DispatchQueue.main.async {
                self.isRecording = false
            }
        }
    }
    #endif
}
