import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var storeService = StoreService.shared

    @State private var showLanguagePicker = false
    @State private var showLevelPicker = false
    @State private var showResetConfirm = false
    @State private var notificationsEnabled = true
    @State private var dailyGoalMinutes = 10

    var body: some View {
        NavigationStack {
            List {
                // Profile section
                Section {
                    HStack(spacing: ThemeSpacing.md) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(appState.currentLanguage.color.opacity(0.2))
                                .frame(width: 60, height: 60)

                            Text(String(appState.displayName.prefix(1)).uppercased())
                                .font(ThemeTypography.displaySmall)
                                .foregroundColor(appState.currentLanguage.color)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(appState.displayName)
                                .font(ThemeTypography.headline)
                                .foregroundColor(ThemeColors.text)

                            HStack(spacing: ThemeSpacing.xs) {
                                Text(appState.currentLanguage.flag)
                                Text(appState.currentLevel.rawValue)
                                    .font(ThemeTypography.label)
                                    .foregroundColor(ThemeColors.textSecondary)
                            }
                        }

                        Spacer()

                        if storeService.hasActiveSubscription {
                            Text("Premium")
                                .font(ThemeTypography.labelSmall)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(ThemeColors.accent)
                                .cornerRadius(ThemeRadius.sm)
                        }
                    }
                    .padding(.vertical, ThemeSpacing.sm)
                }

                // Learning section
                Section("Learning") {
                    Button(action: { showLanguagePicker = true }) {
                        HStack {
                            Label("Language", systemImage: "globe")
                            Spacer()
                            Text("\(appState.currentLanguage.flag) \(appState.currentLanguage.displayName)")
                                .foregroundColor(ThemeColors.textSecondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(ThemeColors.textTertiary)
                        }
                    }
                    .foregroundColor(ThemeColors.text)

                    Button(action: { showLevelPicker = true }) {
                        HStack {
                            Label("Level", systemImage: "chart.bar.fill")
                            Spacer()
                            Text(appState.currentLevel.rawValue)
                                .foregroundColor(ThemeColors.textSecondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(ThemeColors.textTertiary)
                        }
                    }
                    .foregroundColor(ThemeColors.text)

                    HStack {
                        Label("Daily Goal", systemImage: "target")
                        Spacer()
                        Picker("", selection: $dailyGoalMinutes) {
                            Text("5 min").tag(5)
                            Text("10 min").tag(10)
                            Text("15 min").tag(15)
                            Text("20 min").tag(20)
                            Text("30 min").tag(30)
                        }
                        .pickerStyle(.menu)
                    }
                }

                // Stats section
                Section("Your Stats") {
                    StatRow(icon: "flame.fill", title: "Current Streak", value: "\(appState.currentStreak) days", color: ThemeColors.primary)
                    StatRow(icon: "star.fill", title: "Total XP", value: "\(appState.totalXP)", color: ThemeColors.accent)
                    StatRow(icon: "book.fill", title: "Words Learned", value: "\(appState.user?.wordsLearned ?? 0)", color: ThemeColors.secondary)
                    StatRow(icon: "clock.fill", title: "Practice Time", value: "\(appState.user?.conversationMinutes ?? 0) min", color: ThemeColors.success)
                }

                // Notifications section
                Section("Notifications") {
                    Toggle(isOn: $notificationsEnabled) {
                        Label("Daily Reminders", systemImage: "bell.fill")
                    }
                    .tint(ThemeColors.primary)
                }

                // Subscription section
                Section("Subscription") {
                    if storeService.hasActiveSubscription {
                        HStack {
                            Label("Status", systemImage: "checkmark.seal.fill")
                                .foregroundColor(ThemeColors.success)
                            Spacer()
                            Text("Active")
                                .foregroundColor(ThemeColors.success)
                        }

                        Button(action: {}) {
                            Label("Manage Subscription", systemImage: "creditcard")
                        }
                    } else {
                        Button(action: { appState.presentPaywall() }) {
                            HStack {
                                Label("Upgrade to Premium", systemImage: "crown.fill")
                                    .foregroundColor(ThemeColors.accent)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(ThemeColors.textTertiary)
                            }
                        }
                    }

                    Button(action: {
                        Task {
                            await storeService.restorePurchases()
                        }
                    }) {
                        Label("Restore Purchases", systemImage: "arrow.counterclockwise")
                    }
                }

                // Support section
                Section("Support") {
                    Link(destination: URL(string: "mailto:support@lingopal.app")!) {
                        Label("Contact Support", systemImage: "envelope")
                    }

                    Link(destination: URL(string: "https://lingopal.app/privacy")!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }

                    Link(destination: URL(string: "https://lingopal.app/terms")!) {
                        Label("Terms of Service", systemImage: "doc.text")
                    }
                }

                // Danger zone
                Section {
                    Button(role: .destructive, action: { showResetConfirm = true }) {
                        Label("Reset Progress", systemImage: "trash")
                    }
                }

                // App info
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(ThemeColors.textSecondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { appState.navigate(to: .home) }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(ThemeColors.primary)
                    }
                }
            }
        }
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerSheet(
                selectedLanguage: appState.currentLanguage,
                onSelect: { language in
                    appState.user?.selectedLanguage = language
                    appState.storage.saveContext()
                    showLanguagePicker = false
                }
            )
        }
        .sheet(isPresented: $showLevelPicker) {
            LevelPickerSheet(
                selectedLevel: appState.currentLevel,
                onSelect: { level in
                    appState.user?.currentLevel = level
                    appState.storage.saveContext()
                    showLevelPicker = false
                }
            )
        }
        .alert("Reset Progress?", isPresented: $showResetConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                appState.storage.clearAllData()
                appState.navigate(to: .onboarding)
            }
        } message: {
            Text("This will delete all your progress, flashcards, and settings. This action cannot be undone.")
        }
    }
}

// MARK: - Stat Row
struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)

            Text(title)

            Spacer()

            Text(value)
                .foregroundColor(ThemeColors.textSecondary)
                .font(ThemeTypography.label)
        }
    }
}

// MARK: - Language Picker Sheet
struct LanguagePickerSheet: View {
    let selectedLanguage: Language
    let onSelect: (Language) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Language.allCases) { language in
                    Button(action: { onSelect(language) }) {
                        HStack {
                            Text(language.flag)
                                .font(.title)

                            VStack(alignment: .leading) {
                                Text(language.displayName)
                                    .foregroundColor(ThemeColors.text)
                                Text(language.nativeName)
                                    .font(ThemeTypography.caption)
                                    .foregroundColor(ThemeColors.textSecondary)
                            }

                            Spacer()

                            if language == selectedLanguage {
                                Image(systemName: "checkmark")
                                    .foregroundColor(ThemeColors.primary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Level Picker Sheet
struct LevelPickerSheet: View {
    let selectedLevel: CEFRLevel
    let onSelect: (CEFRLevel) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(CEFRLevel.allCases, id: \.self) { level in
                    Button(action: { onSelect(level) }) {
                        HStack {
                            VStack(alignment: .leading) {
                                HStack {
                                    Text(level.rawValue)
                                        .font(ThemeTypography.headline)
                                        .foregroundColor(ThemeColors.text)
                                    Text(level.displayName)
                                        .foregroundColor(ThemeColors.textSecondary)
                                }
                                Text(level.shortDescription)
                                    .font(ThemeTypography.caption)
                                    .foregroundColor(ThemeColors.textTertiary)
                            }

                            Spacer()

                            if level == selectedLevel {
                                Image(systemName: "checkmark")
                                    .foregroundColor(ThemeColors.primary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Level")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
