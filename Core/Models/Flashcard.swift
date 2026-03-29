import Foundation
import SwiftData

// MARK: - Flashcard Model
@Model
final class Flashcard {
    var id: UUID
    var word: String
    var translation: String
    var exampleSentence: String
    var exampleTranslation: String
    var languageRaw: String
    var levelRaw: String
    var audioURL: String?
    var imageURL: String?

    // Spaced Repetition Data
    var easeFactor: Double
    var interval: Int // Days until next review
    var repetitions: Int
    var nextReviewDate: Date
    var lastReviewDate: Date?

    // Statistics
    var timesReviewed: Int
    var timesCorrect: Int
    var createdAt: Date
    var source: FlashcardSource

    var language: Language {
        get { Language(rawValue: languageRaw) ?? .spanish }
        set { languageRaw = newValue.rawValue }
    }

    var level: CEFRLevel {
        get { CEFRLevel(rawValue: levelRaw) ?? .a1 }
        set { levelRaw = newValue.rawValue }
    }

    var accuracy: Double {
        guard timesReviewed > 0 else { return 0 }
        return Double(timesCorrect) / Double(timesReviewed)
    }

    var isDueForReview: Bool {
        nextReviewDate <= Date()
    }

    var masteryLevel: MasteryLevel {
        if repetitions >= 5 && accuracy >= 0.9 {
            return .mastered
        } else if repetitions >= 3 && accuracy >= 0.7 {
            return .learning
        } else {
            return .new
        }
    }

    init(
        id: UUID = UUID(),
        word: String,
        translation: String,
        exampleSentence: String,
        exampleTranslation: String,
        language: Language,
        level: CEFRLevel,
        source: FlashcardSource = .lesson
    ) {
        self.id = id
        self.word = word
        self.translation = translation
        self.exampleSentence = exampleSentence
        self.exampleTranslation = exampleTranslation
        self.languageRaw = language.rawValue
        self.levelRaw = level.rawValue
        self.audioURL = nil
        self.imageURL = nil
        self.easeFactor = 2.5
        self.interval = 1
        self.repetitions = 0
        self.nextReviewDate = Date()
        self.lastReviewDate = nil
        self.timesReviewed = 0
        self.timesCorrect = 0
        self.createdAt = Date()
        self.source = source
    }

    // MARK: - SM-2 Algorithm Implementation
    func review(quality: ReviewQuality) {
        timesReviewed += 1
        lastReviewDate = Date()

        let q = quality.rawValue

        if q >= 3 {
            timesCorrect += 1

            if repetitions == 0 {
                interval = 1
            } else if repetitions == 1 {
                interval = 6
            } else {
                interval = Int(Double(interval) * easeFactor)
            }

            repetitions += 1
        } else {
            repetitions = 0
            interval = 1
        }

        // Update ease factor
        let newEF = easeFactor + (0.1 - Double(5 - q) * (0.08 + Double(5 - q) * 0.02))
        easeFactor = max(1.3, newEF)

        // Set next review date
        nextReviewDate = Calendar.current.date(byAdding: .day, value: interval, to: Date()) ?? Date()
    }
}

// MARK: - Supporting Types
enum FlashcardSource: String, Codable {
    case lesson
    case conversation
    case manual
    case suggested
}

enum MasteryLevel: String, Codable {
    case new
    case learning
    case mastered

    var displayName: String {
        switch self {
        case .new: return "New"
        case .learning: return "Learning"
        case .mastered: return "Mastered"
        }
    }

    var color: String {
        switch self {
        case .new: return "secondary"
        case .learning: return "warning"
        case .mastered: return "success"
        }
    }
}

enum ReviewQuality: Int, CaseIterable {
    case completeBlackout = 0
    case incorrect = 1
    case incorrectButRemembered = 2
    case correctDifficult = 3
    case correctWithHesitation = 4
    case perfectResponse = 5

    var displayName: String {
        switch self {
        case .completeBlackout: return "No idea"
        case .incorrect: return "Wrong"
        case .incorrectButRemembered: return "Almost"
        case .correctDifficult: return "Hard"
        case .correctWithHesitation: return "Good"
        case .perfectResponse: return "Easy"
        }
    }
}

// MARK: - Flashcard Deck
@Model
final class FlashcardDeck {
    var id: UUID
    var name: String
    var deckDescription: String
    var languageRaw: String
    var levelRaw: String
    var cardIds: [UUID]
    var createdAt: Date
    var isSystemDeck: Bool

    var language: Language {
        get { Language(rawValue: languageRaw) ?? .spanish }
        set { languageRaw = newValue.rawValue }
    }

    var level: CEFRLevel {
        get { CEFRLevel(rawValue: levelRaw) ?? .a1 }
        set { levelRaw = newValue.rawValue }
    }

    var cardCount: Int {
        cardIds.count
    }

    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        language: Language,
        level: CEFRLevel,
        isSystemDeck: Bool = false
    ) {
        self.id = id
        self.name = name
        self.deckDescription = description
        self.languageRaw = language.rawValue
        self.levelRaw = level.rawValue
        self.cardIds = []
        self.createdAt = Date()
        self.isSystemDeck = isSystemDeck
    }

    func addCard(_ cardId: UUID) {
        if !cardIds.contains(cardId) {
            cardIds.append(cardId)
        }
    }

    func removeCard(_ cardId: UUID) {
        cardIds.removeAll { $0 == cardId }
    }
}

// MARK: - Review Session
struct FlashcardReviewSession: Identifiable {
    let id: UUID
    let deckId: UUID?
    var cards: [Flashcard]
    var currentIndex: Int
    var results: [UUID: ReviewQuality]
    let startedAt: Date
    var endedAt: Date?

    var currentCard: Flashcard? {
        guard currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }

    var isComplete: Bool {
        currentIndex >= cards.count
    }

    var correctCount: Int {
        results.values.filter { $0.rawValue >= 3 }.count
    }

    var accuracy: Double {
        guard !results.isEmpty else { return 0 }
        return Double(correctCount) / Double(results.count)
    }

    init(deckId: UUID? = nil, cards: [Flashcard]) {
        self.id = UUID()
        self.deckId = deckId
        self.cards = cards.shuffled()
        self.currentIndex = 0
        self.results = [:]
        self.startedAt = Date()
        self.endedAt = nil
    }

    mutating func recordAnswer(quality: ReviewQuality) {
        guard let card = currentCard else { return }
        results[card.id] = quality
        card.review(quality: quality)
        currentIndex += 1

        if isComplete {
            endedAt = Date()
        }
    }
}
