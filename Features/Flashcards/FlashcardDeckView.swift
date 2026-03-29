import SwiftUI

struct FlashcardDeckView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = FlashcardViewModel()

    @State private var showReview = false
    @State private var selectedDeck: FlashcardDeck?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: ThemeSpacing.lg) {
                    // Stats header
                    FlashcardStatsHeader(viewModel: viewModel)

                    // Due cards section
                    if !viewModel.dueCards.isEmpty {
                        DueCardsSection(
                            count: viewModel.dueCards.count,
                            onStartReview: {
                                HapticFeedback.medium()
                                showReview = true
                            }
                        )
                    }

                    // Decks section
                    DecksSection(
                        decks: viewModel.decks,
                        onDeckTap: { deck in
                            selectedDeck = deck
                            showReview = true
                        }
                    )

                    // All cards section
                    AllCardsSection(cards: viewModel.allCards)
                }
                .padding(.horizontal, ThemeSpacing.lg)
                .padding(.bottom, ThemeSpacing.xxl)
            }
            .background(ThemeColors.background)
            .navigationTitle("Flashcards")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { appState.navigate(to: .home) }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(ThemeColors.primary)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { viewModel.showAddCard = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(ThemeColors.primary)
                    }
                }
            }
        }
        .onAppear {
            viewModel.load(language: appState.currentLanguage, level: appState.currentLevel)
        }
        .fullScreenCover(isPresented: $showReview) {
            FlashcardReviewView(
                cards: selectedDeck != nil ? viewModel.cardsForDeck(selectedDeck!) : viewModel.dueCards,
                onComplete: { session in
                    showReview = false
                    selectedDeck = nil
                    viewModel.completeReview(session: session)

                    // Update user stats
                    appState.addXP(session.correctCount * 5)
                }
            )
        }
        .sheet(isPresented: $viewModel.showAddCard) {
            AddFlashcardView(
                language: appState.currentLanguage,
                level: appState.currentLevel,
                onSave: { card in
                    viewModel.addCard(card)
                }
            )
        }
    }
}

// MARK: - Stats Header
struct FlashcardStatsHeader: View {
    @ObservedObject var viewModel: FlashcardViewModel

    var body: some View {
        HStack(spacing: ThemeSpacing.md) {
            StatBadge(
                icon: "rectangle.stack.fill",
                value: "\(viewModel.allCards.count)",
                label: "Total",
                color: ThemeColors.primary
            )

            StatBadge(
                icon: "checkmark.circle.fill",
                value: "\(viewModel.masteredCount)",
                label: "Mastered",
                color: ThemeColors.success
            )

            StatBadge(
                icon: "clock.fill",
                value: "\(viewModel.dueCards.count)",
                label: "Due",
                color: ThemeColors.warning
            )
        }
    }
}

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: ThemeSpacing.xs) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)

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
    }
}

// MARK: - Due Cards Section
struct DueCardsSection: View {
    let count: Int
    let onStartReview: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
            Text("Ready for Review")
                .font(ThemeTypography.headline)
                .foregroundColor(ThemeColors.text)

            Button(action: onStartReview) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(count) cards due")
                            .font(ThemeTypography.headline)
                            .foregroundColor(.white)

                        Text("Review now to maintain your streak")
                            .font(ThemeTypography.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()

                    Image(systemName: "play.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
                .padding(ThemeSpacing.md)
                .background(
                    LinearGradient(
                        colors: [ThemeColors.primary, ThemeColors.primaryDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(ThemeRadius.lg)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Decks Section
struct DecksSection: View {
    let decks: [FlashcardDeck]
    let onDeckTap: (FlashcardDeck) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
            Text("Your Decks")
                .font(ThemeTypography.headline)
                .foregroundColor(ThemeColors.text)

            if decks.isEmpty {
                EmptyDeckPlaceholder()
            } else {
                ForEach(decks, id: \.id) { deck in
                    DeckRow(deck: deck) {
                        onDeckTap(deck)
                    }
                }
            }
        }
    }
}

struct DeckRow: View {
    let deck: FlashcardDeck
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(deck.name)
                        .font(ThemeTypography.headline)
                        .foregroundColor(ThemeColors.text)

                    Text("\(deck.cardCount) cards")
                        .font(ThemeTypography.caption)
                        .foregroundColor(ThemeColors.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(ThemeColors.textTertiary)
            }
            .padding(ThemeSpacing.md)
            .background(ThemeColors.cardBackground)
            .cornerRadius(ThemeRadius.md)
        }
        .buttonStyle(.plain)
    }
}

struct EmptyDeckPlaceholder: View {
    var body: some View {
        VStack(spacing: ThemeSpacing.sm) {
            Image(systemName: "rectangle.stack.badge.plus")
                .font(.system(size: 40))
                .foregroundColor(ThemeColors.textTertiary)

            Text("No decks yet")
                .font(ThemeTypography.body)
                .foregroundColor(ThemeColors.textSecondary)

            Text("Cards from lessons will appear here")
                .font(ThemeTypography.caption)
                .foregroundColor(ThemeColors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, ThemeSpacing.xl)
        .background(ThemeColors.cardBackground)
        .cornerRadius(ThemeRadius.md)
    }
}

// MARK: - All Cards Section
struct AllCardsSection: View {
    let cards: [Flashcard]

    var body: some View {
        VStack(alignment: .leading, spacing: ThemeSpacing.sm) {
            Text("All Cards")
                .font(ThemeTypography.headline)
                .foregroundColor(ThemeColors.text)

            if cards.isEmpty {
                Text("No cards yet. Start a conversation to learn new words!")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
                    .padding(.vertical, ThemeSpacing.md)
            } else {
                LazyVStack(spacing: ThemeSpacing.sm) {
                    ForEach(cards.prefix(10), id: \.id) { card in
                        FlashcardRow(card: card)
                    }
                }
            }
        }
    }
}

struct FlashcardRow: View {
    let card: Flashcard

    var masteryColor: Color {
        switch card.masteryLevel {
        case .new: return ThemeColors.secondary
        case .learning: return ThemeColors.warning
        case .mastered: return ThemeColors.success
        }
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(card.word)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Text(card.translation)
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            Spacer()

            // Mastery indicator
            Circle()
                .fill(masteryColor)
                .frame(width: 12, height: 12)
        }
        .padding(ThemeSpacing.md)
        .background(ThemeColors.cardBackground)
        .cornerRadius(ThemeRadius.md)
    }
}

// MARK: - Flashcard Review View
struct FlashcardReviewView: View {
    let cards: [Flashcard]
    let onComplete: (FlashcardReviewSession) -> Void

    @State private var session: FlashcardReviewSession
    @State private var showAnswer = false
    @State private var cardOffset: CGFloat = 0
    @State private var cardRotation: Double = 0

    @Environment(\.dismiss) private var dismiss

    init(cards: [Flashcard], onComplete: @escaping (FlashcardReviewSession) -> Void) {
        self.cards = cards
        self.onComplete = onComplete
        _session = State(initialValue: FlashcardReviewSession(cards: cards))
    }

    var body: some View {
        ZStack {
            ThemeColors.background
                .ignoresSafeArea()

            VStack(spacing: ThemeSpacing.lg) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(ThemeColors.textSecondary)
                    }

                    Spacer()

                    // Progress
                    Text("\(session.currentIndex + 1)/\(cards.count)")
                        .font(ThemeTypography.headline)
                        .foregroundColor(ThemeColors.text)

                    Spacer()

                    // Score
                    Text("\(session.correctCount) correct")
                        .font(ThemeTypography.label)
                        .foregroundColor(ThemeColors.success)
                }
                .padding(.horizontal, ThemeSpacing.lg)

                // Progress bar
                ProgressBar(progress: session.progress)
                    .padding(.horizontal, ThemeSpacing.lg)

                Spacer()

                // Card
                if let card = session.currentCard {
                    FlashcardCardView(
                        card: card,
                        showAnswer: showAnswer,
                        offset: cardOffset,
                        rotation: cardRotation
                    )
                    .onTapGesture {
                        withAnimation(ThemeAnimation.bouncy) {
                            showAnswer.toggle()
                        }
                    }
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                cardOffset = value.translation.width
                                cardRotation = Double(value.translation.width / 20)
                            }
                            .onEnded { value in
                                handleSwipe(value.translation.width)
                            }
                    )
                } else {
                    // Session complete
                    SessionCompleteView(session: session) {
                        onComplete(session)
                    }
                }

                Spacer()

                // Answer buttons
                if session.currentCard != nil && showAnswer {
                    HStack(spacing: ThemeSpacing.md) {
                        AnswerButton(quality: .incorrect, color: ThemeColors.error) {
                            recordAnswer(.incorrect)
                        }

                        AnswerButton(quality: .correctDifficult, color: ThemeColors.warning) {
                            recordAnswer(.correctDifficult)
                        }

                        AnswerButton(quality: .correctWithHesitation, color: ThemeColors.success) {
                            recordAnswer(.correctWithHesitation)
                        }

                        AnswerButton(quality: .perfectResponse, color: ThemeColors.secondary) {
                            recordAnswer(.perfectResponse)
                        }
                    }
                    .padding(.horizontal, ThemeSpacing.lg)
                } else if session.currentCard != nil {
                    Text("Tap card to reveal answer")
                        .font(ThemeTypography.body)
                        .foregroundColor(ThemeColors.textSecondary)
                }

                Spacer()
                    .frame(height: ThemeSpacing.xl)
            }
        }
    }

    private func handleSwipe(_ translation: CGFloat) {
        if translation > 100 {
            // Swipe right = correct
            withAnimation(ThemeAnimation.springy) {
                cardOffset = 500
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                recordAnswer(.correctWithHesitation)
            }
        } else if translation < -100 {
            // Swipe left = incorrect
            withAnimation(ThemeAnimation.springy) {
                cardOffset = -500
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                recordAnswer(.incorrect)
            }
        } else {
            withAnimation(ThemeAnimation.bouncy) {
                cardOffset = 0
                cardRotation = 0
            }
        }
    }

    private func recordAnswer(_ quality: ReviewQuality) {
        HapticFeedback.light()
        session.recordAnswer(quality: quality)

        // Reset card state
        withAnimation(ThemeAnimation.smooth) {
            cardOffset = 0
            cardRotation = 0
            showAnswer = false
        }

        // Check if complete
        if session.isComplete {
            HapticFeedback.success()
        }
    }
}

// MARK: - Flashcard Card View
struct FlashcardCardView: View {
    let card: Flashcard
    let showAnswer: Bool
    let offset: CGFloat
    let rotation: Double

    var body: some View {
        VStack(spacing: ThemeSpacing.lg) {
            // Front (word)
            Text(card.word)
                .font(ThemeTypography.displayMedium)
                .foregroundColor(ThemeColors.text)

            if showAnswer {
                Divider()
                    .padding(.horizontal, ThemeSpacing.xl)

                // Back (translation)
                VStack(spacing: ThemeSpacing.md) {
                    Text(card.translation)
                        .font(ThemeTypography.headline)
                        .foregroundColor(ThemeColors.primary)

                    Text(card.exampleSentence)
                        .font(ThemeTypography.body)
                        .foregroundColor(ThemeColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .italic()

                    Text(card.exampleTranslation)
                        .font(ThemeTypography.caption)
                        .foregroundColor(ThemeColors.textTertiary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(ThemeSpacing.xl)
        .frame(height: 300)
        .background(ThemeColors.cardBackground)
        .cornerRadius(ThemeRadius.xl)
        .shadow(
            color: ThemeShadow.large.color,
            radius: ThemeShadow.large.radius,
            x: 0,
            y: ThemeShadow.large.y
        )
        .padding(.horizontal, ThemeSpacing.lg)
        .offset(x: offset)
        .rotationEffect(.degrees(rotation))
    }
}

// MARK: - Answer Button
struct AnswerButton: View {
    let quality: ReviewQuality
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: iconName)
                    .font(.title2)
                Text(quality.displayName)
                    .font(ThemeTypography.caption)
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, ThemeSpacing.sm)
            .background(color.opacity(0.1))
            .cornerRadius(ThemeRadius.md)
        }
        .buttonStyle(.plain)
    }

    var iconName: String {
        switch quality {
        case .completeBlackout, .incorrect, .incorrectButRemembered:
            return "xmark"
        case .correctDifficult:
            return "hand.thumbsup"
        case .correctWithHesitation:
            return "checkmark"
        case .perfectResponse:
            return "star.fill"
        }
    }
}

// MARK: - Session Complete View
struct SessionCompleteView: View {
    let session: FlashcardReviewSession
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: ThemeSpacing.lg) {
            Image(systemName: "party.popper.fill")
                .font(.system(size: 60))
                .foregroundColor(ThemeColors.accent)

            Text("Session Complete!")
                .font(ThemeTypography.displaySmall)
                .foregroundColor(ThemeColors.text)

            VStack(spacing: ThemeSpacing.sm) {
                Text("\(session.correctCount)/\(session.cards.count) correct")
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.success)

                Text("\(Int(session.accuracy * 100))% accuracy")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            Button(action: onDone) {
                Text("Done")
                    .primaryButtonStyle()
                    .padding(.horizontal, ThemeSpacing.xl)
            }
        }
    }
}

// MARK: - Add Flashcard View
struct AddFlashcardView: View {
    let language: Language
    let level: CEFRLevel
    let onSave: (Flashcard) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var word = ""
    @State private var translation = ""
    @State private var example = ""
    @State private var exampleTranslation = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Word") {
                    TextField("Word in \(language.displayName)", text: $word)
                    TextField("English translation", text: $translation)
                }

                Section("Example") {
                    TextField("Example sentence", text: $example)
                    TextField("Example translation", text: $exampleTranslation)
                }
            }
            .navigationTitle("Add Flashcard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let card = Flashcard(
                            word: word,
                            translation: translation,
                            exampleSentence: example,
                            exampleTranslation: exampleTranslation,
                            language: language,
                            level: level,
                            source: .manual
                        )
                        onSave(card)
                        dismiss()
                    }
                    .disabled(word.isEmpty || translation.isEmpty)
                }
            }
        }
    }
}

#Preview {
    FlashcardDeckView()
        .environmentObject(AppState())
}
