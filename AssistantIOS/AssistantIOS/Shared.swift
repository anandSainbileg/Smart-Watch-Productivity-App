import Foundation

struct ChatRequest: Codable {
    let model: String
    let messages: [ChatMessage]
}

struct ChatMessage: Codable, Identifiable, Hashable {
    let id = UUID()  // Unique ID for each message
    let role: String
    let content: String
}

struct ChatResponse: Codable {
    let choices: [Choice]
}

struct Choice: Codable {
    let message: ChatMessage
}

// Updated Subtask model with a custom initializer to default isBreak to false if missing.
struct Subtask: Identifiable, Codable {
    let id: UUID
    var title: String         // Short title for display
    var guide: String         // Detailed instructions (shown on "Show Details")
    var duration: TimeInterval  // Duration in seconds (we convert minutes to seconds in the parser)
    var isBreak: Bool

    // Provide a default initializer
    init(title: String, guide: String, duration: TimeInterval, isBreak: Bool = false) {
        self.id = UUID()
        self.title = title
        self.guide = guide
        self.duration = duration
        self.isBreak = isBreak
    }
    
    // Custom decoding: if "isBreak" is missing, default to false.
    private enum CodingKeys: String, CodingKey {
        case title, guide, duration, isBreak
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.title = try container.decode(String.self, forKey: .title)
        self.guide = try container.decode(String.self, forKey: .guide)
        self.duration = try container.decode(Double.self, forKey: .duration)
        self.isBreak = (try? container.decode(Bool.self, forKey: .isBreak)) ?? false
        self.id = UUID()
    }
}
