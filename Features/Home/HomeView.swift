import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState

    @State private var showContent = false
    @State private var dueFlashcards: [Flashcard] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ThemeSpacing.lg) {
                    // Header with greeting
                    HeaderSection()
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : -20)

                    // Stats cards
                    StatsSection()
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 20)

                    // Quick actions
                    QuickActionsSection()
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 20)

                    // Continue learning
                    ContinueLearningSection()
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 20)

                    // Lesson grid
                    LessonGridSection()
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 20)
                }
                .padding(.horizontal, ThemeSpacing.lg)
                .padding(.bottom, ThemeSpacing.xxl)
            }
            .background(ThemeColors.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: ThemeSpacing.xs) {
                        Text(appState.currentLanguage.flag)
                            .font(.title2)
                        Text("LingoPal")
                            .font(ThemeTypography.headline)
                            .foregroundColor(ThemeColors.text)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { appState.openSettings() }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(ThemeColors.textSecondary)
                    }
                }
            }
        }
        .onAppear {
            loadData()
            withAnimation(ThemeAnimation.smooth.delay(0.1)) {
                showContent = true
            }
        }
    }

    private func loadData() {
        dueFlashcards = appState.storage.fetchDueFlashcards(
            for: appState.currentLanguage,
            limit: 10
        )
    }
}

// MARK: - Header Section
struct HeaderSection: View {
    @EnvironmentObject var appState: AppState

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return "Good morning"
        } else if hour < 17 {
            return "Good afternoon"
        } else {
            return "Good evening"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
            Text("\(greeting), \(appState.displayName)!")
                .font(ThemeTypography.displaySmall)
                .foregroundColor(ThemeColors.text)

            Text("Ready to practice \(appState.currentLanguage.displayName)?")
                .font(ThemeTypography.body)
                .foregroundColor(ThemeColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, ThemeSpacing.md)
    }
}

// MARK: - Stats Section
struct StatsSection: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        HStack(spacing: ThemeSpacing.md) {
            StatCard(
                icon: "flame.fill",
                value: "\(appState.currentStreak)",
                label: "Day Streak",
                color: ThemeColors.primary
            )

            StatCard(
                icon: "star.fill",
                value: "\(appState.totalXP)",
                label: "Total XP",
                color: ThemeColors.accent
            )

            StatCard(
                icon: "chart.bar.fill",
                value: appState.currentLevel.rawValue,
                label: "Level",
                color: ThemeColors.secondary
            )
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: ThemeSpacing.xs) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(ThemeTypography.headline)
                .foregroundColor(ThemeColors.text)

            Text(label)
                .font(ThemeTypography.caption)
                .foregroundColor(ThemeColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, ThemeSpacing.md)
        .background(ThemeColors.cardBackground)
        .cornerRadius(ThemeRadius.md)
        .shadow(
            color: ThemeShadow.small.color,
            radius: ThemeShadow.small.radius,
            x: 0,
            y: ThemeShadow.small.y
        )
    }
}

// MARK: - Quick Actions Section
struct QuickActionsSection: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.md) {
            Text("Quick Actions")
                .font(ThemeTypography.headline)
                .foregroundColor(ThemeColors.text)

            HStack(spacing: ThemeSpacing.md) {
                // Start conversation
                QuickActionButton(
                    icon: "bubble.left.and.bubble.right.fill",
                    title: "Free Talk",
                    subtitle: "Practice conversation",
                    gradient: [ThemeColors.primary, ThemeColors.primaryDark]
                ) {
                    HapticFeedback.medium()
                    appState.startConversation()
                }

                // Flashcards
                QuickActionButton(
                    icon: "rectangle.stack.fill",
                    title: "Flashcards",
                    subtitle: "Review vocabulary",
                    gradient: [ThemeColors.secondary, ThemeColors.secondaryDark]
                ) {
                    HapticFeedback.medium()
                    appState.openFlashcards()
                }
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let gradient: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(.white)

                Spacer()

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(ThemeTypography.headline)
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(ThemeTypography.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(ThemeSpacing.md)
            .frame(height: 130)
            .background(
                LinearGradient(
                    colors: gradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(ThemeRadius.lg)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Continue Learning Section
struct ContinueLearningSection: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.md) {
            HStack {
                Text("Your Progress")
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Spacer()

                Text("\(appState.currentLevel.rawValue) • \(Int(appState.levelProgress * 100))%")
                    .font(ThemeTypography.label)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            // Progress card
            VStack(spacing: ThemeSpacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(appState.currentLevel.displayName)
                            .font(ThemeTypography.headline)
                            .foregroundColor(ThemeColors.text)

                        Text(appState.currentLevel.shortDescription)
                            .font(ThemeTypography.caption)
                            .foregroundColor(ThemeColors.textSecondary)
                    }

                    Spacer()

                    if let nextLevel = appState.currentLevel.nextLevel {
                        VStack(alignment: .trailing) {
                            Text("Next: \(nextLevel.rawValue)")
                                .font(ThemeTypography.label)
                                .foregroundColor(ThemeColors.primary)

                            Text("\(appState.user?.xpToNextLevel ?? 0) XP to go")
                                .font(ThemeTypography.caption)
                                .foregroundColor(ThemeColors.textSecondary)
                        }
                    }
                }

                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(ThemeColors.backgroundTertiary)
                            .frame(height: 12)

                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [ThemeColors.primary, ThemeColors.secondary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * appState.levelProgress, height: 12)
                    }
                }
                .frame(height: 12)
            }
            .padding(ThemeSpacing.md)
            .background(ThemeColors.cardBackground)
            .cornerRadius(ThemeRadius.lg)
            .shadow(
                color: ThemeShadow.small.color,
                radius: ThemeShadow.small.radius,
                x: 0,
                y: ThemeShadow.small.y
            )
        }
    }
}

// MARK: - Lesson Grid Section
struct LessonGridSection: View {
    @EnvironmentObject var appState: AppState

    private var lessons: [Lesson] {
        appState.storage.fetchLessons(
            for: appState.currentLanguage,
            level: appState.currentLevel
        )
    }

    private var topics: [LessonTopic] {
        appState.currentLevel.lessonTopics
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.md) {
            Text("Today's Lessons")
                .font(ThemeTypography.headline)
                .foregroundColor(ThemeColors.text)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: ThemeSpacing.md) {
                ForEach(Array(topics.prefix(6).enumerated()), id: \.element.id) { index, topic in
                    LessonCard(topic: topic, index: index) {
                        HapticFeedback.medium()
                        // Find matching lesson or create session
                        let matchingLesson = lessons.first { $0.title == topic.title }
                        appState.startConversation(lessonId: matchingLesson?.id)
                    }
                }
            }
        }
    }
}

struct LessonCard: View {
    let topic: LessonTopic
    let index: Int
    let action: () -> Void

    private var cardColor: Color {
        let colors: [Color] = [
            ThemeColors.primary,
            ThemeColors.secondary,
            ThemeColors.accent,
            ThemeColors.success,
            ThemeColors.portuguese,
            ThemeColors.warning
        ]
        return colors[index % colors.count]
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
                Image(systemName: topic.icon)
                    .font(.title2)
                    .foregroundColor(cardColor)
                    .frame(width: 44, height: 44)
                    .background(cardColor.opacity(0.15))
                    .cornerRadius(ThemeRadius.md)

                Text(topic.title)
                    .font(ThemeTypography.labelLarge)
                    .foregroundColor(ThemeColors.text)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack {
                    Image(systemName: "clock")
                        .font(.caption2)
                    Text("5 min")
                        .font(ThemeTypography.caption)
                }
                .foregroundColor(ThemeColors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(ThemeSpacing.md)
            .background(ThemeColors.cardBackground)
            .cornerRadius(ThemeRadius.lg)
            .shadow(
                color: ThemeShadow.small.color,
                radius: ThemeShadow.small.radius,
                x: 0,
                y: ThemeShadow.small.y
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
}
