import Foundation
import SwiftData

// MARK: - Model Container Configuration
@MainActor
class LocalStorage {
    static let shared = LocalStorage()

    let container: ModelContainer

    init() {
        let schema = Schema([
            User.self,
            Lesson.self,
            Flashcard.self,
            FlashcardDeck.self
        ])

        let configuration = ModelConfiguration(
            "LingoPal",
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            container = try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var context: ModelContext {
        container.mainContext
    }

    // MARK: - User Operations
    func fetchUser() -> User? {
        let descriptor = FetchDescriptor<User>()
        return try? context.fetch(descriptor).first
    }

    func createUser(
        displayName: String,
        language: Language,
        level: CEFRLevel
    ) -> User {
        let user = User(
            displayName: displayName,
            selectedLanguage: language,
            currentLevel: level
        )
        context.insert(user)
        saveContext()
        return user
    }

    func updateUser(_ updates: (User) -> Void) {
        guard let user = fetchUser() else { return }
        updates(user)
        saveContext()
    }

    // MARK: - Lesson Operations
    func fetchLessons(for language: Language, level: CEFRLevel) -> [Lesson] {
        let languageRaw = language.rawValue
        let levelRaw = level.rawValue

        var descriptor = FetchDescriptor<Lesson>(
            predicate: #Predicate { lesson in
                lesson.languageRaw == languageRaw && lesson.levelRaw == levelRaw
            }
        )
        descriptor.sortBy = [SortDescriptor(\.title)]

        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchCompletedLessons() -> [Lesson] {
        var descriptor = FetchDescriptor<Lesson>(
            predicate: #Predicate { lesson in
                lesson.isCompleted
            }
        )
        descriptor.sortBy = [SortDescriptor(\.completedAt, order: .reverse)]

        return (try? context.fetch(descriptor)) ?? []
    }

    func createLesson(
        title: String,
        description: String,
        language: Language,
        level: CEFRLevel,
        topicIcon: String,
        xpReward: Int = 25
    ) -> Lesson {
        let lesson = Lesson(
            title: title,
            description: description,
            language: language,
            level: level,
            topicIcon: topicIcon,
            xpReward: xpReward
        )
        context.insert(lesson)
        saveContext()
        return lesson
    }

    // MARK: - Flashcard Operations
    func fetchFlashcards(for language: Language) -> [Flashcard] {
        let languageRaw = language.rawValue

        var descriptor = FetchDescriptor<Flashcard>(
            predicate: #Predicate { card in
                card.languageRaw == languageRaw
            }
        )
        descriptor.sortBy = [SortDescriptor(\.createdAt, order: .reverse)]

        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchDueFlashcards(for language: Language, limit: Int = 20) -> [Flashcard] {
        let languageRaw = language.rawValue
        let now = Date()

        var descriptor = FetchDescriptor<Flashcard>(
            predicate: #Predicate { card in
                card.languageRaw == languageRaw && card.nextReviewDate <= now
            }
        )
        descriptor.sortBy = [SortDescriptor(\.nextReviewDate)]
        descriptor.fetchLimit = limit

        return (try? context.fetch(descriptor)) ?? []
    }

    func createFlashcard(
        word: String,
        translation: String,
        exampleSentence: String,
        exampleTranslation: String,
        language: Language,
        level: CEFRLevel,
        source: FlashcardSource = .lesson
    ) -> Flashcard {
        let card = Flashcard(
            word: word,
            translation: translation,
            exampleSentence: exampleSentence,
            exampleTranslation: exampleTranslation,
            language: language,
            level: level,
            source: source
        )
        context.insert(card)
        saveContext()
        return card
    }

    // MARK: - Flashcard Deck Operations
    func fetchDecks(for language: Language) -> [FlashcardDeck] {
        let languageRaw = language.rawValue

        var descriptor = FetchDescriptor<FlashcardDeck>(
            predicate: #Predicate { deck in
                deck.languageRaw == languageRaw
            }
        )
        descriptor.sortBy = [SortDescriptor(\.createdAt, order: .reverse)]

        return (try? context.fetch(descriptor)) ?? []
    }

    func createDeck(
        name: String,
        description: String,
        language: Language,
        level: CEFRLevel
    ) -> FlashcardDeck {
        let deck = FlashcardDeck(
            name: name,
            description: description,
            language: language,
            level: level
        )
        context.insert(deck)
        saveContext()
        return deck
    }

    // MARK: - Statistics
    func getTotalWordsLearned(for language: Language) -> Int {
        fetchFlashcards(for: language).filter { $0.masteryLevel == .mastered }.count
    }

    func getStreakDays() -> Int {
        fetchUser()?.currentStreak ?? 0
    }

    func getTotalXP() -> Int {
        fetchUser()?.totalXP ?? 0
    }

    // MARK: - Seed Initial Data
    func seedInitialData(for language: Language, level: CEFRLevel) {
        // Check if lessons already exist
        let existingLessons = fetchLessons(for: language, level: level)
        guard existingLessons.isEmpty else { return }

        // Create lessons based on topics
        let topics = level.lessonTopics
        for topic in topics {
            _ = createLesson(
                title: topic.title,
                description: "Practice \(topic.title.lowercased()) in \(language.displayName)",
                language: language,
                level: level,
                topicIcon: topic.icon
            )
        }

        // Create starter flashcard deck
        let deck = createDeck(
            name: "\(level.rawValue) Essentials",
            description: "Core vocabulary for \(level.displayName)",
            language: language,
            level: level
        )

        // Add starter flashcards
        let starterCards = getStarterFlashcards(for: language, level: level)
        for (word, translation, example, exampleTranslation) in starterCards {
            let card = createFlashcard(
                word: word,
                translation: translation,
                exampleSentence: example,
                exampleTranslation: exampleTranslation,
                language: language,
                level: level
            )
            deck.addCard(card.id)
        }

        saveContext()
    }

    private func getStarterFlashcards(for language: Language, level: CEFRLevel) -> [(String, String, String, String)] {
        switch language {
        case .spanish:
            return [
                ("Hola", "Hello", "¡Hola! ¿Cómo estás?", "Hello! How are you?"),
                ("Gracias", "Thank you", "Muchas gracias por tu ayuda.", "Thank you very much for your help."),
                ("Buenos días", "Good morning", "Buenos días, señora.", "Good morning, ma'am."),
                ("Por favor", "Please", "Un café, por favor.", "A coffee, please."),
                ("Adiós", "Goodbye", "¡Adiós! Hasta mañana.", "Goodbye! See you tomorrow.")
            ]
        case .french:
            return [
                ("Bonjour", "Hello", "Bonjour, comment allez-vous?", "Hello, how are you?"),
                ("Merci", "Thank you", "Merci beaucoup!", "Thank you very much!"),
                ("S'il vous plaît", "Please", "Un croissant, s'il vous plaît.", "A croissant, please."),
                ("Au revoir", "Goodbye", "Au revoir, à bientôt!", "Goodbye, see you soon!"),
                ("Oui", "Yes", "Oui, je comprends.", "Yes, I understand.")
            ]
        case .german:
            return [
                ("Guten Tag", "Good day", "Guten Tag, wie geht es Ihnen?", "Good day, how are you?"),
                ("Danke", "Thank you", "Danke schön!", "Thank you very much!"),
                ("Bitte", "Please/You're welcome", "Bitte schön!", "You're welcome!"),
                ("Auf Wiedersehen", "Goodbye", "Auf Wiedersehen!", "Goodbye!"),
                ("Ja", "Yes", "Ja, ich verstehe.", "Yes, I understand.")
            ]
        case .italian:
            return [
                ("Ciao", "Hello/Bye", "Ciao, come stai?", "Hi, how are you?"),
                ("Grazie", "Thank you", "Grazie mille!", "Thanks a lot!"),
                ("Per favore", "Please", "Un caffè, per favore.", "A coffee, please."),
                ("Arrivederci", "Goodbye", "Arrivederci, a presto!", "Goodbye, see you soon!"),
                ("Buongiorno", "Good morning", "Buongiorno, signora.", "Good morning, ma'am.")
            ]
        case .portuguese:
            return [
                ("Olá", "Hello", "Olá, como está?", "Hello, how are you?"),
                ("Obrigado", "Thank you", "Muito obrigado!", "Thank you very much!"),
                ("Por favor", "Please", "Um café, por favor.", "A coffee, please."),
                ("Adeus", "Goodbye", "Adeus, até amanhã!", "Goodbye, see you tomorrow!"),
                ("Bom dia", "Good morning", "Bom dia, senhor.", "Good morning, sir.")
            ]
        }
    }

    // MARK: - Save Context
    func saveContext() {
        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }

    // MARK: - Clear All Data
    func clearAllData() {
        do {
            try context.delete(model: User.self)
            try context.delete(model: Lesson.self)
            try context.delete(model: Flashcard.self)
            try context.delete(model: FlashcardDeck.self)
            saveContext()
        } catch {
            print("Failed to clear data: \(error)")
        }
    }

    /// Reset all data for UI testing
    func resetAllData() {
        clearAllData()
    }
}
