import Foundation
import SwiftData

// MARK: - Lesson Model
@Model
final class Lesson {
    var id: UUID
    var title: String
    var lessonDescription: String
    var languageRaw: String
    var levelRaw: String
    var topicIcon: String
    var estimatedMinutes: Int
    var xpReward: Int
    var isCompleted: Bool
    var completedAt: Date?
    var bestScore: Int
    var timesCompleted: Int

    var language: Language {
        get { Language(rawValue: languageRaw) ?? .spanish }
        set { languageRaw = newValue.rawValue }
    }

    var level: CEFRLevel {
        get { CEFRLevel(rawValue: levelRaw) ?? .a1 }
        set { levelRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        language: Language,
        level: CEFRLevel,
        topicIcon: String,
        estimatedMinutes: Int = 5,
        xpReward: Int = 25
    ) {
        self.id = id
        self.title = title
        self.lessonDescription = description
        self.languageRaw = language.rawValue
        self.levelRaw = level.rawValue
        self.topicIcon = topicIcon
        self.estimatedMinutes = estimatedMinutes
        self.xpReward = xpReward
        self.isCompleted = false
        self.completedAt = nil
        self.bestScore = 0
        self.timesCompleted = 0
    }

    func markCompleted(score: Int) {
        isCompleted = true
        completedAt = Date()
        timesCompleted += 1
        bestScore = max(bestScore, score)
    }
}

// MARK: - Conversation Session
struct ConversationSession: Identifiable, Codable {
    let id: UUID
    let lessonId: UUID?
    let language: Language
    let level: CEFRLevel
    var messages: [ConversationMessage]
    var startedAt: Date
    var endedAt: Date?
    var xpEarned: Int
    var wordsLearned: [String]
    var pronunciationScores: [Double]

    var duration: TimeInterval {
        let end = endedAt ?? Date()
        return end.timeIntervalSince(startedAt)
    }

    var durationMinutes: Int {
        Int(duration / 60)
    }

    var averagePronunciationScore: Double {
        guard !pronunciationScores.isEmpty else { return 0 }
        return pronunciationScores.reduce(0, +) / Double(pronunciationScores.count)
    }

    init(
        id: UUID = UUID(),
        lessonId: UUID? = nil,
        language: Language,
        level: CEFRLevel
    ) {
        self.id = id
        self.lessonId = lessonId
        self.language = language
        self.level = level
        self.messages = []
        self.startedAt = Date()
        self.endedAt = nil
        self.xpEarned = 0
        self.wordsLearned = []
        self.pronunciationScores = []
    }

    mutating func addMessage(_ message: ConversationMessage) {
        messages.append(message)
    }

    mutating func end(xpEarned: Int) {
        self.endedAt = Date()
        self.xpEarned = xpEarned
    }
}

// MARK: - Conversation Message
struct ConversationMessage: Identifiable, Codable {
    let id: UUID
    let role: MessageRole
    let content: String
    let timestamp: Date
    var pronunciationScore: Double?
    var corrections: [Correction]?

    init(
        id: UUID = UUID(),
        role: MessageRole,
        content: String,
        timestamp: Date = Date(),
        pronunciationScore: Double? = nil,
        corrections: [Correction]? = nil
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.pronunciationScore = pronunciationScore
        self.corrections = corrections
    }
}

enum MessageRole: String, Codable {
    case user
    case tutor
    case system
}

struct Correction: Identifiable, Codable {
    let id: UUID
    let original: String
    let corrected: String
    let explanation: String

    init(id: UUID = UUID(), original: String, corrected: String, explanation: String) {
        self.id = id
        self.original = original
        self.corrected = corrected
        self.explanation = explanation
    }
}

// MARK: - Conversation Context for AI
struct ConversationContext: Codable {
    let language: Language
    let level: CEFRLevel
    let lessonTopic: String?
    let previousMessages: [ConversationMessage]
    let userProfile: UserContextProfile

    var systemPrompt: String {
        """
        You are a friendly, encouraging language tutor named \(language.tutorName) helping a student learn \(language.displayName).

        Student Level: \(level.rawValue) (\(level.displayName))
        \(lessonTopic.map { "Current Topic: \($0)" } ?? "Free Conversation")

        Guidelines:
        - Speak primarily in \(language.displayName), with English translations when needed for \(level.rawValue) level
        - For A1/A2: Use simple vocabulary and short sentences. Provide English translations in parentheses.
        - For B1/B2: Use more complex structures. Only translate difficult words.
        - For C1/C2: Speak naturally like a native speaker. Use idioms and expressions.

        - Gently correct pronunciation and grammar mistakes
        - Encourage the student and celebrate progress
        - If the student struggles, offer hints or simpler alternatives
        - Keep responses conversational and natural (2-4 sentences typically)
        - Occasionally suggest words to add to flashcards

        Personality: Warm, patient, encouraging, and playful. Use appropriate enthusiasm.
        """
    }
}

struct UserContextProfile: Codable {
    let displayName: String
    let totalLessons: Int
    let currentStreak: Int
}

// MARK: - AI Response Types
struct TutorResponse: Codable {
    let message: String
    let translation: String?
    let corrections: [Correction]?
    let suggestedFlashcards: [SuggestedFlashcard]?
    let pronunciationTip: String?
    let encouragement: String?
}

struct SuggestedFlashcard: Codable {
    let word: String
    let translation: String
    let exampleSentence: String
}

struct PronunciationFeedback: Codable {
    let score: Double // 0-100
    let overallFeedback: String
    let wordFeedback: [WordPronunciationFeedback]
}

struct WordPronunciationFeedback: Codable {
    let word: String
    let score: Double
    let feedback: String
    let suggestion: String?
}
