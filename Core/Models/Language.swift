import SwiftUI

// MARK: - Supported Languages
enum Language: String, CaseIterable, Codable, Identifiable {
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case italian = "it"
    case portuguese = "pt"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .spanish: return "Spanish"
        case .french: return "French"
        case .german: return "German"
        case .italian: return "Italian"
        case .portuguese: return "Portuguese"
        }
    }

    var nativeName: String {
        switch self {
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .italian: return "Italiano"
        case .portuguese: return "Português"
        }
    }

    var flag: String {
        switch self {
        case .spanish: return "🇪🇸"
        case .french: return "🇫🇷"
        case .german: return "🇩🇪"
        case .italian: return "🇮🇹"
        case .portuguese: return "🇵🇹"
        }
    }

    var color: Color {
        switch self {
        case .spanish: return ThemeColors.spanish
        case .french: return ThemeColors.french
        case .german: return ThemeColors.german
        case .italian: return ThemeColors.italian
        case .portuguese: return ThemeColors.portuguese
        }
    }

    var localeIdentifier: String {
        switch self {
        case .spanish: return "es-ES"
        case .french: return "fr-FR"
        case .german: return "de-DE"
        case .italian: return "it-IT"
        case .portuguese: return "pt-PT"
        }
    }

    var speechVoiceIdentifier: String {
        switch self {
        case .spanish: return "com.apple.voice.compact.es-ES.Monica"
        case .french: return "com.apple.voice.compact.fr-FR.Thomas"
        case .german: return "com.apple.voice.compact.de-DE.Anna"
        case .italian: return "com.apple.voice.compact.it-IT.Alice"
        case .portuguese: return "com.apple.voice.compact.pt-PT.Joana"
        }
    }

    var greeting: String {
        switch self {
        case .spanish: return "¡Hola!"
        case .french: return "Bonjour!"
        case .german: return "Hallo!"
        case .italian: return "Ciao!"
        case .portuguese: return "Olá!"
        }
    }

    var tutorName: String {
        switch self {
        case .spanish: return "Sofia"
        case .french: return "Pierre"
        case .german: return "Hans"
        case .italian: return "Marco"
        case .portuguese: return "Ana"
        }
    }
}

// MARK: - Language Statistics
struct LanguageProgress: Codable {
    var language: Language
    var currentLevel: CEFRLevel
    var lessonsCompleted: Int
    var totalXP: Int
    var streak: Int
    var lastPracticeDate: Date?
    var wordsLearned: Int
    var conversationMinutes: Int

    var levelProgress: Double {
        // Progress within current level (0.0 - 1.0)
        let xpForLevel = currentLevel.requiredXP
        let xpInLevel = totalXP - currentLevel.cumulativeXP
        return min(1.0, Double(xpInLevel) / Double(xpForLevel))
    }

    init(language: Language) {
        self.language = language
        self.currentLevel = .a1
        self.lessonsCompleted = 0
        self.totalXP = 0
        self.streak = 0
        self.lastPracticeDate = nil
        self.wordsLearned = 0
        self.conversationMinutes = 0
    }
}
