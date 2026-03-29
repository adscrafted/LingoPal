import Foundation
import SwiftUI

@MainActor
class FlashcardViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var allCards: [Flashcard] = []
    @Published var dueCards: [Flashcard] = []
    @Published var decks: [FlashcardDeck] = []
    @Published var showAddCard = false

    // MARK: - Private Properties
    private var language: Language = .spanish
    private var level: CEFRLevel = .a1
    private let storage = LocalStorage.shared

    // MARK: - Computed Properties
    var masteredCount: Int {
        allCards.filter { $0.masteryLevel == .mastered }.count
    }

    var learningCount: Int {
        allCards.filter { $0.masteryLevel == .learning }.count
    }

    var newCount: Int {
        allCards.filter { $0.masteryLevel == .new }.count
    }

    // MARK: - Load Data
    func load(language: Language, level: CEFRLevel) {
        self.language = language
        self.level = level

        refresh()
    }

    func refresh() {
        allCards = storage.fetchFlashcards(for: language)
        dueCards = storage.fetchDueFlashcards(for: language)
        decks = storage.fetchDecks(for: language)
    }

    // MARK: - Card Management
    func addCard(_ card: Flashcard) {
        storage.context.insert(card)
        storage.saveContext()
        refresh()
    }

    func cardsForDeck(_ deck: FlashcardDeck) -> [Flashcard] {
        allCards.filter { deck.cardIds.contains($0.id) }
    }

    // MARK: - Review
    func completeReview(session: FlashcardReviewSession) {
        // Cards are already updated via the SM-2 algorithm during the review
        storage.saveContext()
        refresh()
    }

    // MARK: - Statistics
    func accuracyForPeriod(days: Int) -> Double {
        // Calculate average accuracy over the last N days
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let recentCards = allCards.filter { ($0.lastReviewDate ?? Date.distantPast) > cutoffDate }

        guard !recentCards.isEmpty else { return 0 }

        let totalAccuracy = recentCards.reduce(0.0) { $0 + $1.accuracy }
        return totalAccuracy / Double(recentCards.count)
    }

    func reviewsForPeriod(days: Int) -> Int {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return allCards.filter { ($0.lastReviewDate ?? Date.distantPast) > cutoffDate }.reduce(0) { $0 + 1 }
    }
}
