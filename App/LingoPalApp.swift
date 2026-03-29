import SwiftUI
import SwiftData

@main
struct LingoPalApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environment(\.appState, appState)
                .modelContainer(LocalStorage.shared.container)
        }
    }
}

// MARK: - Content View (Root Navigation)
struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            ThemeColors.background
                .ignoresSafeArea()

            Group {
                switch appState.currentScreen {
                case .splash:
                    SplashView()

                case .onboarding:
                    OnboardingView()

                case .paywall:
                    PaywallView()

                case .home:
                    HomeView()

                case .conversation(let lessonId):
                    ConversationView(lessonId: lessonId)

                case .flashcards:
                    FlashcardDeckView()

                case .settings:
                    SettingsView()
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
        .animation(ThemeAnimation.smooth, value: appState.currentScreen)
        .sheet(isPresented: $appState.showPaywall) {
            PaywallView(isModal: true)
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .environmentObject(AppState())
}
