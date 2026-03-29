import SwiftUI
import AVFoundation

struct ConversationView: View {
    @EnvironmentObject var appState: AppState

    let lessonId: UUID?

    @StateObject private var viewModel = ConversationViewModel()

    @State private var showTranscript = true
    @State private var sessionStartTime = Date()
    @State private var xpEarned = 0

    var body: some View {
        ZStack {
            // Background
            ThemeColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                ConversationHeader(
                    language: appState.currentLanguage,
                    onClose: endSession
                )

                // Main content
                GeometryReader { geometry in
                    VStack(spacing: 0) {
                        // Camera and Avatar section
                        HStack(spacing: ThemeSpacing.sm) {
                            // User camera preview
                            CameraPreviewView()
                                .frame(width: geometry.size.width * 0.45)
                                .frame(height: 200)
                                .cornerRadius(ThemeRadius.lg)
                                .overlay(
                                    VStack {
                                        Spacer()
                                        HStack {
                                            Text("You")
                                                .font(ThemeTypography.labelSmall)
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.black.opacity(0.5))
                                                .cornerRadius(ThemeRadius.sm)
                                            Spacer()
                                        }
                                        .padding(8)
                                    }
                                )

                            // Avatar
                            AvatarView(
                                language: appState.currentLanguage,
                                emotion: viewModel.currentEmotion,
                                isSpeaking: viewModel.isTutorSpeaking
                            )
                            .frame(width: geometry.size.width * 0.45)
                            .frame(height: 200)
                        }
                        .padding(.horizontal, ThemeSpacing.md)
                        .padding(.top, ThemeSpacing.md)

                        // Audio level indicator
                        if viewModel.isListening {
                            AudioLevelIndicator(level: viewModel.audioLevel)
                                .padding(.top, ThemeSpacing.sm)
                        }

                        // Transcript
                        if showTranscript {
                            TranscriptView(messages: viewModel.messages)
                                .frame(maxHeight: .infinity)
                        } else {
                            Spacer()
                        }

                        // Bottom controls
                        ConversationControls(
                            isListening: viewModel.isListening,
                            isTutorSpeaking: viewModel.isTutorSpeaking,
                            onMicTap: toggleListening,
                            onHelpTap: { viewModel.showHelp = true },
                            onTranscriptTap: { showTranscript.toggle() }
                        )
                    }
                }
            }

            // Help overlay
            if viewModel.showHelp {
                HelpOverlay(
                    suggestedPhrases: viewModel.suggestedPhrases,
                    onDismiss: { viewModel.showHelp = false },
                    onPhraseSelect: { phrase in
                        viewModel.showHelp = false
                        viewModel.speakPhrase(phrase)
                    }
                )
            }

            // Loading overlay
            if viewModel.isProcessing {
                ProcessingOverlay()
            }
        }
        .onAppear {
            viewModel.setup(
                language: appState.currentLanguage,
                level: appState.currentLevel,
                lessonId: lessonId
            )
            sessionStartTime = Date()
        }
        .onDisappear {
            viewModel.cleanup()
        }
    }

    private func toggleListening() {
        HapticFeedback.medium()
        if viewModel.isListening {
            viewModel.stopListening()
        } else {
            viewModel.startListening()
        }
    }

    private func endSession() {
        HapticFeedback.light()

        // Calculate session stats
        let sessionMinutes = Int(Date().timeIntervalSince(sessionStartTime) / 60)
        let wordsLearned = viewModel.suggestedFlashcards.count

        // Update user progress
        appState.completeLesson(
            xp: viewModel.xpEarned,
            wordsLearned: wordsLearned,
            minutes: max(1, sessionMinutes)
        )

        appState.endConversation()
    }
}

// MARK: - Conversation Header
struct ConversationHeader: View {
    let language: Language
    let onClose: () -> Void

    @State private var sessionTime: TimeInterval = 0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack {
            // Close button
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.title3)
                    .foregroundColor(ThemeColors.text)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            // Session info
            VStack(spacing: 2) {
                Text(language.tutorName)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Text(formattedTime)
                    .font(ThemeTypography.caption)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            Spacer()

            // Language flag
            Text(language.flag)
                .font(.title)
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, ThemeSpacing.md)
        .padding(.vertical, ThemeSpacing.sm)
        .background(ThemeColors.cardBackground)
        .onReceive(timer) { _ in
            sessionTime += 1
        }
    }

    private var formattedTime: String {
        let minutes = Int(sessionTime) / 60
        let seconds = Int(sessionTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Camera Preview
struct CameraPreviewView: View {
    var body: some View {
        ZStack {
            // Placeholder for camera
            ThemeColors.backgroundTertiary

            Image(systemName: "person.fill")
                .font(.system(size: 50))
                .foregroundColor(ThemeColors.textTertiary)

            // In production, this would use AVCaptureVideoPreviewLayer
            // CameraPreview()
        }
    }
}

// MARK: - Avatar View
struct AvatarView: View {
    let language: Language
    let emotion: AvatarService.Emotion
    let isSpeaking: Bool

    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: ThemeRadius.lg)
                .fill(
                    LinearGradient(
                        colors: [language.color.opacity(0.3), language.color.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Speaking pulse
            if isSpeaking {
                Circle()
                    .fill(language.color.opacity(0.2))
                    .scaleEffect(pulseScale)
                    .frame(width: 120, height: 120)
            }

            // Avatar
            VStack(spacing: ThemeSpacing.sm) {
                ZStack {
                    Circle()
                        .fill(ThemeColors.cardBackground)
                        .frame(width: 100, height: 100)

                    Text(String(language.tutorName.prefix(1)))
                        .font(.system(size: 50, weight: .bold, design: .rounded))
                        .foregroundColor(language.color)
                }

                Text(language.tutorName)
                    .font(ThemeTypography.label)
                    .foregroundColor(ThemeColors.text)
            }

            // Tutor label
            VStack {
                Spacer()
                HStack {
                    Text("Tutor")
                        .font(ThemeTypography.labelSmall)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(language.color)
                        .cornerRadius(ThemeRadius.sm)
                    Spacer()
                }
                .padding(8)
            }
        }
        .onChange(of: isSpeaking) { _, speaking in
            if speaking {
                withAnimation(
                    Animation.easeInOut(duration: 0.8)
                        .repeatForever(autoreverses: true)
                ) {
                    pulseScale = 1.2
                }
            } else {
                withAnimation(.easeOut(duration: 0.3)) {
                    pulseScale = 1.0
                }
            }
        }
    }
}

// MARK: - Audio Level Indicator
struct AudioLevelIndicator: View {
    let level: Float

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<10, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(barColor(for: index))
                    .frame(width: 6, height: barHeight(for: index))
            }
        }
        .frame(height: 30)
        .padding(.horizontal, ThemeSpacing.lg)
    }

    private func barHeight(for index: Int) -> CGFloat {
        let threshold = Float(index) / 10.0
        let isActive = level > threshold
        return isActive ? CGFloat(10 + index * 2) : 6
    }

    private func barColor(for index: Int) -> Color {
        let threshold = Float(index) / 10.0
        if level > threshold {
            if index < 6 {
                return ThemeColors.success
            } else if index < 8 {
                return ThemeColors.warning
            } else {
                return ThemeColors.error
            }
        }
        return ThemeColors.backgroundTertiary
    }
}

// MARK: - Transcript View
struct TranscriptView: View {
    let messages: [ConversationMessage]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: ThemeSpacing.sm) {
                    ForEach(messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                }
                .padding(ThemeSpacing.md)
            }
            .onChange(of: messages.count) { _, _ in
                if let lastMessage = messages.last {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
        }
    }
}

struct MessageBubble: View {
    let message: ConversationMessage

    private var isUser: Bool {
        message.role == .user
    }

    var body: some View {
        HStack {
            if isUser { Spacer() }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(ThemeTypography.body)
                    .foregroundColor(isUser ? .white : ThemeColors.text)

                if let score = message.pronunciationScore {
                    HStack(spacing: 4) {
                        Image(systemName: score >= 70 ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        Text("\(Int(score))% pronunciation")
                            .font(ThemeTypography.caption)
                    }
                    .foregroundColor(score >= 70 ? ThemeColors.success : ThemeColors.warning)
                }

                if let corrections = message.corrections, !corrections.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(corrections) { correction in
                            Text("\"\(correction.original)\" → \"\(correction.corrected)\"")
                                .font(ThemeTypography.caption)
                                .foregroundColor(ThemeColors.warning)
                        }
                    }
                }
            }
            .padding(ThemeSpacing.sm)
            .background(isUser ? ThemeColors.primary : ThemeColors.cardBackground)
            .cornerRadius(ThemeRadius.md)

            if !isUser { Spacer() }
        }
    }
}

// MARK: - Conversation Controls
struct ConversationControls: View {
    let isListening: Bool
    let isTutorSpeaking: Bool
    let onMicTap: () -> Void
    let onHelpTap: () -> Void
    let onTranscriptTap: () -> Void

    var body: some View {
        HStack(spacing: ThemeSpacing.lg) {
            // Help button
            Button(action: onHelpTap) {
                VStack(spacing: 4) {
                    Image(systemName: "lightbulb.fill")
                        .font(.title2)
                    Text("Help")
                        .font(ThemeTypography.caption)
                }
                .foregroundColor(ThemeColors.textSecondary)
            }

            Spacer()

            // Mic button
            Button(action: onMicTap) {
                ZStack {
                    Circle()
                        .fill(isListening ? ThemeColors.error : ThemeColors.primary)
                        .frame(width: 72, height: 72)
                        .shadow(color: (isListening ? ThemeColors.error : ThemeColors.primary).opacity(0.3), radius: 8)

                    Image(systemName: isListening ? "stop.fill" : "mic.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
            }
            .disabled(isTutorSpeaking)
            .opacity(isTutorSpeaking ? 0.5 : 1)

            Spacer()

            // Transcript toggle
            Button(action: onTranscriptTap) {
                VStack(spacing: 4) {
                    Image(systemName: "text.bubble.fill")
                        .font(.title2)
                    Text("Transcript")
                        .font(ThemeTypography.caption)
                }
                .foregroundColor(ThemeColors.textSecondary)
            }
        }
        .padding(.horizontal, ThemeSpacing.xl)
        .padding(.vertical, ThemeSpacing.lg)
        .background(ThemeColors.cardBackground)
    }
}

// MARK: - Help Overlay
struct HelpOverlay: View {
    let suggestedPhrases: [String]
    let onDismiss: () -> Void
    let onPhraseSelect: (String) -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: ThemeSpacing.md) {
                HStack {
                    Text("Need help?")
                        .font(ThemeTypography.headline)
                        .foregroundColor(ThemeColors.text)

                    Spacer()

                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(ThemeColors.textTertiary)
                    }
                }

                Text("Try saying one of these phrases:")
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)

                ForEach(suggestedPhrases, id: \.self) { phrase in
                    Button(action: { onPhraseSelect(phrase) }) {
                        Text(phrase)
                            .font(ThemeTypography.body)
                            .foregroundColor(ThemeColors.primary)
                            .frame(maxWidth: .infinity)
                            .padding(ThemeSpacing.md)
                            .background(ThemeColors.primary.opacity(0.1))
                            .cornerRadius(ThemeRadius.md)
                    }
                }
            }
            .padding(ThemeSpacing.lg)
            .background(ThemeColors.cardBackground)
            .cornerRadius(ThemeRadius.xl)
            .padding(ThemeSpacing.lg)
        }
    }
}

// MARK: - Processing Overlay
struct ProcessingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: ThemeSpacing.md) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)

                Text("Processing...")
                    .font(ThemeTypography.body)
                    .foregroundColor(.white)
            }
            .padding(ThemeSpacing.xl)
            .background(Color.black.opacity(0.6))
            .cornerRadius(ThemeRadius.lg)
        }
    }
}

#Preview {
    ConversationView(lessonId: nil)
        .environmentObject(AppState())
}
