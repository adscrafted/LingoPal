import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState

    @State private var currentPage = 0
    @State private var selectedLanguage: Language?
    @State private var selectedLevel: CEFRLevel?
    @State private var userName = ""
    @State private var isAssessing = false

    private let totalPages = 4

    var body: some View {
        ZStack {
            ThemeColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress indicator
                ProgressBar(progress: Double(currentPage + 1) / Double(totalPages))
                    .padding(.horizontal, ThemeSpacing.lg)
                    .padding(.top, ThemeSpacing.md)

                // Page content
                TabView(selection: $currentPage) {
                    WelcomePage(userName: $userName)
                        .tag(0)

                    LanguageSelectionPage(selectedLanguage: $selectedLanguage)
                        .tag(1)

                    LevelAssessmentPage(
                        selectedLanguage: selectedLanguage ?? .spanish,
                        selectedLevel: $selectedLevel,
                        isAssessing: $isAssessing
                    )
                    .tag(2)

                    MeetTutorPage(
                        language: selectedLanguage ?? .spanish,
                        level: selectedLevel ?? .a1
                    )
                    .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(ThemeAnimation.springy, value: currentPage)

                // Navigation buttons
                HStack(spacing: ThemeSpacing.md) {
                    if currentPage > 0 {
                        Button(action: previousPage) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(ThemeTypography.button)
                            .foregroundColor(ThemeColors.textSecondary)
                        }
                    }

                    Spacer()

                    Button(action: nextPage) {
                        HStack {
                            Text(currentPage == totalPages - 1 ? "Get Started" : "Continue")
                            if currentPage < totalPages - 1 {
                                Image(systemName: "chevron.right")
                            }
                        }
                        .primaryButtonStyle()
                        .frame(width: currentPage == 0 && userName.isEmpty ? nil : 160)
                    }
                    .disabled(!canContinue)
                    .opacity(canContinue ? 1 : 0.5)
                }
                .padding(.horizontal, ThemeSpacing.lg)
                .padding(.bottom, ThemeSpacing.xl)
            }
        }
    }

    private var canContinue: Bool {
        switch currentPage {
        case 0: return !userName.trimmingCharacters(in: .whitespaces).isEmpty
        case 1: return selectedLanguage != nil
        case 2: return selectedLevel != nil && !isAssessing
        case 3: return true
        default: return true
        }
    }

    private func nextPage() {
        HapticFeedback.light()

        if currentPage < totalPages - 1 {
            withAnimation(ThemeAnimation.springy) {
                currentPage += 1
            }
        } else {
            completeOnboarding()
        }
    }

    private func previousPage() {
        HapticFeedback.light()
        withAnimation(ThemeAnimation.springy) {
            currentPage -= 1
        }
    }

    private func completeOnboarding() {
        guard let language = selectedLanguage,
              let level = selectedLevel else { return }

        HapticFeedback.success()
        appState.createUser(
            displayName: userName,
            language: language,
            level: level
        )
        appState.completeOnboarding()
    }
}

// MARK: - Progress Bar
struct ProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(ThemeColors.backgroundTertiary)
                    .frame(height: 8)

                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [ThemeColors.primary, ThemeColors.secondary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * progress, height: 8)
                    .animation(ThemeAnimation.smooth, value: progress)
            }
        }
        .frame(height: 8)
    }
}

// MARK: - Welcome Page
struct WelcomePage: View {
    @Binding var userName: String

    @State private var avatarScale: CGFloat = 0.8
    @State private var showContent = false

    var body: some View {
        VStack(spacing: ThemeSpacing.xl) {
            Spacer()

            // Avatar waving
            ZStack {
                Circle()
                    .fill(ThemeColors.accent.opacity(0.2))
                    .frame(width: 180, height: 180)

                Image(systemName: "hand.wave.fill")
                    .font(.system(size: 80))
                    .foregroundColor(ThemeColors.accent)
                    .rotationEffect(.degrees(-15))
            }
            .scaleEffect(avatarScale)
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 0.5)
                        .repeatForever(autoreverses: true)
                ) {
                    avatarScale = 1.0
                }
            }

            VStack(spacing: ThemeSpacing.md) {
                Text("Welcome to LingoPal!")
                    .font(ThemeTypography.displayMedium)
                    .foregroundColor(ThemeColors.text)
                    .multilineTextAlignment(.center)

                Text("Your personal AI language tutor.\nLet's start by getting to know you.")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 20)

            // Name input
            VStack(alignment: .leading, spacing: ThemeSpacing.xs) {
                Text("What should we call you?")
                    .font(ThemeTypography.label)
                    .foregroundColor(ThemeColors.textSecondary)

                TextField("Your name", text: $userName)
                    .inputFieldStyle()
            }
            .padding(.horizontal, ThemeSpacing.lg)
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 20)

            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(ThemeAnimation.smooth.delay(0.3)) {
                showContent = true
            }
        }
    }
}

// MARK: - Language Selection Page
struct LanguageSelectionPage: View {
    @Binding var selectedLanguage: Language?

    var body: some View {
        VStack(spacing: ThemeSpacing.lg) {
            Spacer()
                .frame(height: ThemeSpacing.xl)

            VStack(spacing: ThemeSpacing.sm) {
                Text("Choose Your Language")
                    .font(ThemeTypography.displaySmall)
                    .foregroundColor(ThemeColors.text)

                Text("Which language would you like to learn?")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: ThemeSpacing.md) {
                    ForEach(Language.allCases) { language in
                        LanguageCard(
                            language: language,
                            isSelected: selectedLanguage == language
                        ) {
                            HapticFeedback.selection()
                            withAnimation(ThemeAnimation.bouncy) {
                                selectedLanguage = language
                            }
                        }
                    }
                }
                .padding(.horizontal, ThemeSpacing.lg)
            }

            Spacer()
        }
    }
}

// MARK: - Language Card
struct LanguageCard: View {
    let language: Language
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: ThemeSpacing.sm) {
                Text(language.flag)
                    .font(.system(size: 50))

                Text(language.displayName)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Text(language.nativeName)
                    .font(ThemeTypography.caption)
                    .foregroundColor(ThemeColors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, ThemeSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: ThemeRadius.lg)
                    .fill(isSelected ? language.color.opacity(0.15) : ThemeColors.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ThemeRadius.lg)
                    .stroke(isSelected ? language.color : Color.clear, lineWidth: 3)
            )
            .shadow(
                color: isSelected ? language.color.opacity(0.3) : ThemeShadow.small.color,
                radius: isSelected ? 8 : ThemeShadow.small.radius,
                x: 0,
                y: isSelected ? 4 : ThemeShadow.small.y
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Level Assessment Page
struct LevelAssessmentPage: View {
    let selectedLanguage: Language
    @Binding var selectedLevel: CEFRLevel?
    @Binding var isAssessing: Bool

    @State private var showQuiz = false
    @State private var currentQuestionIndex = 0
    @State private var answers: [Int] = []

    private var questions: [AssessmentQuestion] {
        AssessmentGenerator.questions(for: selectedLanguage)
    }

    var body: some View {
        VStack(spacing: ThemeSpacing.lg) {
            Spacer()
                .frame(height: ThemeSpacing.xl)

            VStack(spacing: ThemeSpacing.sm) {
                Text("What's Your Level?")
                    .font(ThemeTypography.displaySmall)
                    .foregroundColor(ThemeColors.text)

                Text("Take a quick quiz or select your level")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            if showQuiz {
                QuizView(
                    questions: questions,
                    currentIndex: $currentQuestionIndex,
                    answers: $answers,
                    onComplete: { determineLevel() }
                )
            } else {
                VStack(spacing: ThemeSpacing.md) {
                    // Quick quiz option
                    Button(action: { startQuiz() }) {
                        HStack {
                            Image(systemName: "brain.head.profile")
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Take Quick Quiz")
                                    .font(ThemeTypography.headline)
                                Text("5 questions to find your level")
                                    .font(ThemeTypography.caption)
                                    .foregroundColor(ThemeColors.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .padding(ThemeSpacing.md)
                        .background(ThemeColors.primary.opacity(0.1))
                        .cornerRadius(ThemeRadius.md)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(ThemeColors.primary)

                    Text("or select your level")
                        .font(ThemeTypography.caption)
                        .foregroundColor(ThemeColors.textTertiary)

                    // Level selection
                    ScrollView {
                        VStack(spacing: ThemeSpacing.sm) {
                            ForEach(CEFRLevel.allCases, id: \.self) { level in
                                LevelCard(
                                    level: level,
                                    isSelected: selectedLevel == level
                                ) {
                                    HapticFeedback.selection()
                                    withAnimation(ThemeAnimation.bouncy) {
                                        selectedLevel = level
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, ThemeSpacing.lg)
            }

            Spacer()
        }
    }

    private func startQuiz() {
        HapticFeedback.light()
        isAssessing = true
        withAnimation(ThemeAnimation.smooth) {
            showQuiz = true
        }
    }

    private func determineLevel() {
        // Count correct answers per level
        var levelScores: [CEFRLevel: Int] = [:]

        for (index, answer) in answers.enumerated() where index < questions.count {
            let question = questions[index]
            if answer == question.correctAnswer {
                levelScores[question.level, default: 0] += 1
            }
        }

        // Determine level based on scores
        var determinedLevel: CEFRLevel = .a1

        if (levelScores[.b2] ?? 0) > 0 {
            determinedLevel = .b2
        } else if (levelScores[.b1] ?? 0) > 0 {
            determinedLevel = .b1
        } else if (levelScores[.a2] ?? 0) > 0 {
            determinedLevel = .a2
        }

        HapticFeedback.success()
        withAnimation(ThemeAnimation.bouncy) {
            selectedLevel = determinedLevel
            showQuiz = false
            isAssessing = false
        }
    }
}

// MARK: - Quiz View
struct QuizView: View {
    let questions: [AssessmentQuestion]
    @Binding var currentIndex: Int
    @Binding var answers: [Int]
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: ThemeSpacing.lg) {
            // Progress
            Text("Question \(currentIndex + 1) of \(questions.count)")
                .font(ThemeTypography.label)
                .foregroundColor(ThemeColors.textSecondary)

            if currentIndex < questions.count {
                let question = questions[currentIndex]

                Text(question.question)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(spacing: ThemeSpacing.sm) {
                    ForEach(0..<question.options.count, id: \.self) { index in
                        Button(action: { selectAnswer(index) }) {
                            Text(question.options[index])
                                .font(ThemeTypography.body)
                                .foregroundColor(ThemeColors.text)
                                .frame(maxWidth: .infinity)
                                .padding(ThemeSpacing.md)
                                .background(ThemeColors.cardBackground)
                                .cornerRadius(ThemeRadius.md)
                                .overlay(
                                    RoundedRectangle(cornerRadius: ThemeRadius.md)
                                        .stroke(ThemeColors.backgroundTertiary, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, ThemeSpacing.lg)
            }
        }
    }

    private func selectAnswer(_ index: Int) {
        HapticFeedback.light()
        answers.append(index)

        if currentIndex < questions.count - 1 {
            withAnimation(ThemeAnimation.smooth) {
                currentIndex += 1
            }
        } else {
            onComplete()
        }
    }
}

// MARK: - Level Card
struct LevelCard: View {
    let level: CEFRLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(level.rawValue)
                            .font(ThemeTypography.headline)
                            .foregroundColor(isSelected ? ThemeColors.primary : ThemeColors.text)

                        Text("• \(level.displayName)")
                            .font(ThemeTypography.body)
                            .foregroundColor(ThemeColors.textSecondary)
                    }

                    Text(level.shortDescription)
                        .font(ThemeTypography.caption)
                        .foregroundColor(ThemeColors.textTertiary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(ThemeColors.primary)
                        .font(.title2)
                }
            }
            .padding(ThemeSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: ThemeRadius.md)
                    .fill(isSelected ? ThemeColors.primary.opacity(0.1) : ThemeColors.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ThemeRadius.md)
                    .stroke(isSelected ? ThemeColors.primary : ThemeColors.backgroundTertiary, lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Meet Tutor Page
struct MeetTutorPage: View {
    let language: Language
    let level: CEFRLevel

    @State private var avatarScale: CGFloat = 0
    @State private var showMessage = false

    var body: some View {
        VStack(spacing: ThemeSpacing.xl) {
            Spacer()

            // Tutor avatar
            ZStack {
                Circle()
                    .fill(language.color.opacity(0.15))
                    .frame(width: 200, height: 200)

                Text(String(language.tutorName.prefix(1)))
                    .font(.system(size: 80, weight: .bold, design: .rounded))
                    .foregroundColor(language.color)
            }
            .scaleEffect(avatarScale)

            VStack(spacing: ThemeSpacing.md) {
                Text("Meet \(language.tutorName)!")
                    .font(ThemeTypography.displayMedium)
                    .foregroundColor(ThemeColors.text)

                Text("Your personal \(language.displayName) tutor")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
            }
            .opacity(showMessage ? 1 : 0)
            .offset(y: showMessage ? 0 : 20)

            // Speech bubble
            VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
                Text("\"\(language.greeting) I'm excited to help you learn \(language.displayName)!\"")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.text)
                    .italic()

                Text("Starting at \(level.rawValue) level")
                    .font(ThemeTypography.caption)
                    .foregroundColor(ThemeColors.textSecondary)
            }
            .padding(ThemeSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: ThemeRadius.lg)
                    .fill(ThemeColors.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ThemeRadius.lg)
                    .stroke(language.color.opacity(0.3), lineWidth: 1)
            )
            .padding(.horizontal, ThemeSpacing.lg)
            .opacity(showMessage ? 1 : 0)
            .offset(y: showMessage ? 0 : 20)

            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(ThemeAnimation.bouncy.delay(0.2)) {
                avatarScale = 1.0
            }
            withAnimation(ThemeAnimation.smooth.delay(0.5)) {
                showMessage = true
            }
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
}
