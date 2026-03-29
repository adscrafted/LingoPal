import Foundation
import SwiftData

// MARK: - User Model
@Model
final class User {
    var id: UUID
    var createdAt: Date
    var displayName: String
    var selectedLanguageRaw: String
    var currentLevelRaw: String
    var totalXP: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastActiveDate: Date?
    var lessonsCompleted: Int
    var wordsLearned: Int
    var conversationMinutes: Int
    var hasCompletedOnboarding: Bool
    var hasActiveSubscription: Bool
    var subscriptionExpiryDate: Date?
    var avatarImageData: Data?

    // Computed properties
    var selectedLanguage: Language {
        get { Language(rawValue: selectedLanguageRaw) ?? .spanish }
        set { selectedLanguageRaw = newValue.rawValue }
    }

    var currentLevel: CEFRLevel {
        get { CEFRLevel(rawValue: currentLevelRaw) ?? .a1 }
        set { currentLevelRaw = newValue.rawValue }
    }

    var levelProgress: Double {
        let xpForLevel = currentLevel.requiredXP
        let xpInLevel = totalXP - currentLevel.cumulativeXP
        return min(1.0, max(0.0, Double(xpInLevel) / Double(xpForLevel)))
    }

    var xpToNextLevel: Int {
        let xpInLevel = totalXP - currentLevel.cumulativeXP
        return max(0, currentLevel.requiredXP - xpInLevel)
    }

    var shouldUpdateStreak: Bool {
        guard let lastActive = lastActiveDate else { return true }
        return !Calendar.current.isDateInToday(lastActive)
    }

    var streakIsActive: Bool {
        guard let lastActive = lastActiveDate else { return false }
        let calendar = Calendar.current
        return calendar.isDateInToday(lastActive) || calendar.isDateInYesterday(lastActive)
    }

    init(
        id: UUID = UUID(),
        displayName: String = "",
        selectedLanguage: Language = .spanish,
        currentLevel: CEFRLevel = .a1
    ) {
        self.id = id
        self.createdAt = Date()
        self.displayName = displayName
        self.selectedLanguageRaw = selectedLanguage.rawValue
        self.currentLevelRaw = currentLevel.rawValue
        self.totalXP = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastActiveDate = nil
        self.lessonsCompleted = 0
        self.wordsLearned = 0
        self.conversationMinutes = 0
        self.hasCompletedOnboarding = false
        self.hasActiveSubscription = false
        self.subscriptionExpiryDate = nil
        self.avatarImageData = nil
    }

    // MARK: - Methods
    func addXP(_ amount: Int) {
        totalXP += amount

        // Check for level up
        if let nextLevel = currentLevel.nextLevel {
            let xpNeeded = nextLevel.cumulativeXP
            if totalXP >= xpNeeded {
                currentLevel = nextLevel
            }
        }
    }

    func updateStreak() {
        guard shouldUpdateStreak else { return }

        if streakIsActive {
            currentStreak += 1
            longestStreak = max(longestStreak, currentStreak)
        } else {
            currentStreak = 1
        }

        lastActiveDate = Date()
    }

    func completeLesson(xpEarned: Int, wordsLearned: Int, minutes: Int) {
        addXP(xpEarned)
        self.lessonsCompleted += 1
        self.wordsLearned += wordsLearned
        self.conversationMinutes += minutes
        updateStreak()
    }
}

// MARK: - User Statistics
struct UserStatistics {
    let totalXP: Int
    let currentStreak: Int
    let longestStreak: Int
    let lessonsCompleted: Int
    let wordsLearned: Int
    let conversationHours: Double
    let currentLevel: CEFRLevel
    let levelProgress: Double

    init(from user: User) {
        self.totalXP = user.totalXP
        self.currentStreak = user.currentStreak
        self.longestStreak = user.longestStreak
        self.lessonsCompleted = user.lessonsCompleted
        self.wordsLearned = user.wordsLearned
        self.conversationHours = Double(user.conversationMinutes) / 60.0
        self.currentLevel = user.currentLevel
        self.levelProgress = user.levelProgress
    }
}

// MARK: - Daily Goal
struct DailyGoal: Codable {
    var xpTarget: Int
    var minutesTarget: Int
    var lessonsTarget: Int

    var xpProgress: Int = 0
    var minutesProgress: Int = 0
    var lessonsProgress: Int = 0

    var date: Date = Date()

    var xpPercentage: Double {
        guard xpTarget > 0 else { return 0 }
        return min(1.0, Double(xpProgress) / Double(xpTarget))
    }

    var minutesPercentage: Double {
        guard minutesTarget > 0 else { return 0 }
        return min(1.0, Double(minutesProgress) / Double(minutesTarget))
    }

    var lessonsPercentage: Double {
        guard lessonsTarget > 0 else { return 0 }
        return min(1.0, Double(lessonsProgress) / Double(lessonsTarget))
    }

    var isComplete: Bool {
        xpProgress >= xpTarget && minutesProgress >= minutesTarget && lessonsProgress >= lessonsTarget
    }

    static let `default` = DailyGoal(xpTarget: 50, minutesTarget: 10, lessonsTarget: 1)
}
