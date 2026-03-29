import SwiftUI
import SwiftData

// MARK: - App State
@MainActor
class AppState: ObservableObject {
    // MARK: - Navigation
    enum AppScreen: Equatable {
        case splash
        case onboarding
        case paywall
        case home
        case conversation(lessonId: UUID?)
        case flashcards
        case settings
    }

    @Published var currentScreen: AppScreen = .splash
    @Published var showPaywall = false

    // MARK: - User State
    @Published var user: User?
    @Published var isLoading = false

    // MARK: - Services
    let storage = LocalStorage.shared
    let openRouter = OpenRouterService.shared
    let avatarService = AvatarService.shared
    let speechService = SpeechService.shared
    let storeService = StoreService.shared

    // MARK: - Initialization
    init() {
        // Check for UI testing reset flag
        if CommandLine.arguments.contains("--reset-state") {
            storage.resetAllData()
        }
        loadUser()
    }

    // MARK: - User Management
    func loadUser() {
        user = storage.fetchUser()

        if let user = user {
            if user.hasCompletedOnboarding {
                // Check subscription status
                if storeService.hasActiveSubscription || user.hasActiveSubscription {
                    currentScreen = .home
                } else {
                    currentScreen = .paywall
                }
            } else {
                currentScreen = .onboarding
            }
        } else {
            currentScreen = .splash
        }
    }

    func createUser(displayName: String, language: Language, level: CEFRLevel) {
        let newUser = storage.createUser(
            displayName: displayName,
            language: language,
            level: level
        )
        user = newUser

        // Seed initial data for selected language/level
        storage.seedInitialData(for: language, level: level)
    }

    func completeOnboarding() {
        guard let user = user else { return }
        user.hasCompletedOnboarding = true
        storage.saveContext()
        currentScreen = .paywall
    }

    func activateSubscription() {
        guard let user = user else { return }
        user.hasActiveSubscription = true
        storage.saveContext()
        currentScreen = .home
    }

    // MARK: - Navigation
    func navigate(to screen: AppScreen) {
        withAnimation(ThemeAnimation.smooth) {
            currentScreen = screen
        }
    }

    func presentPaywall() {
        showPaywall = true
    }

    func dismissPaywall() {
        showPaywall = false
    }

    // MARK: - Conversation
    func startConversation(lessonId: UUID? = nil) {
        navigate(to: .conversation(lessonId: lessonId))
    }

    func endConversation() {
        navigate(to: .home)
    }

    // MARK: - Flashcards
    func openFlashcards() {
        navigate(to: .flashcards)
    }

    // MARK: - Settings
    func openSettings() {
        navigate(to: .settings)
    }

    // MARK: - Progress Updates
    func addXP(_ amount: Int) {
        user?.addXP(amount)
        storage.saveContext()
    }

    func updateStreak() {
        user?.updateStreak()
        storage.saveContext()
    }

    func completeLesson(xp: Int, wordsLearned: Int, minutes: Int) {
        user?.completeLesson(xpEarned: xp, wordsLearned: wordsLearned, minutes: minutes)
        storage.saveContext()
    }

    // MARK: - Computed Properties
    var currentLanguage: Language {
        user?.selectedLanguage ?? .spanish
    }

    var currentLevel: CEFRLevel {
        user?.currentLevel ?? .a1
    }

    var displayName: String {
        user?.displayName ?? "Learner"
    }

    var totalXP: Int {
        user?.totalXP ?? 0
    }

    var currentStreak: Int {
        user?.currentStreak ?? 0
    }

    var levelProgress: Double {
        user?.levelProgress ?? 0
    }
}

// MARK: - Environment Key
struct AppStateKey: EnvironmentKey {
    @MainActor static let defaultValue: AppState = AppState()
}

extension EnvironmentValues {
    @MainActor
    var appState: AppState {
        get { self[AppStateKey.self] }
        set { self[AppStateKey.self] = newValue }
    }
}
