import Foundation
import SwiftUI

@MainActor
class ConversationViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var messages: [ConversationMessage] = []
    @Published var isListening = false
    @Published var isTutorSpeaking = false
    @Published var isProcessing = false
    @Published var audioLevel: Float = 0
    @Published var currentEmotion: AvatarService.Emotion = .neutral
    @Published var showHelp = false
    @Published var suggestedPhrases: [String] = []
    @Published var suggestedFlashcards: [SuggestedFlashcard] = []
    @Published var xpEarned = 0

    // MARK: - Private Properties
    private var language: Language = .spanish
    private var level: CEFRLevel = .a1
    private var lessonId: UUID?
    private var session: ConversationSession?

    private let openRouter = OpenRouterService.shared
    private let speechService = SpeechService.shared
    private let avatarService = AvatarService.shared

    // MARK: - Setup
    func setup(language: Language, level: CEFRLevel, lessonId: UUID?) {
        self.language = language
        self.level = level
        self.lessonId = lessonId

        // Initialize session
        session = ConversationSession(
            lessonId: lessonId,
            language: language,
            level: level
        )

        // Load suggested phrases for current level
        loadSuggestedPhrases()

        // Start with tutor greeting
        sendTutorGreeting()
    }

    func cleanup() {
        stopListening()
        speechService.stopSpeaking()
    }

    // MARK: - Listening
    func startListening() {
        guard !isTutorSpeaking else { return }

        Task {
            do {
                try await speechService.startListening(language: language)
                isListening = true
                currentEmotion = .neutral

                // Monitor audio level
                monitorAudioLevel()
            } catch {
                print("Failed to start listening: \(error)")
            }
        }
    }

    func stopListening() {
        guard isListening else { return }

        speechService.stopListening()
        isListening = false

        // Get transcribed text and process
        let transcribedText = speechService.getTranscribedText()
        if !transcribedText.trimmingCharacters(in: .whitespaces).isEmpty {
            processUserInput(transcribedText)
        }
    }

    private func monitorAudioLevel() {
        // Update audio level periodically while listening
        Task {
            while isListening {
                audioLevel = speechService.audioLevel
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
            }
        }
    }

    // MARK: - Speech
    func speakPhrase(_ phrase: String) {
        // Add as user message
        addUserMessage(phrase)

        // Send to tutor
        sendToTutor(phrase)
    }

    // MARK: - Message Processing
    private func processUserInput(_ text: String) {
        addUserMessage(text)
        sendToTutor(text)
    }

    private func addUserMessage(_ text: String) {
        let message = ConversationMessage(
            role: .user,
            content: text
        )
        messages.append(message)
        session?.addMessage(message)
    }

    private func addTutorMessage(_ text: String, corrections: [Correction]? = nil) {
        let message = ConversationMessage(
            role: .tutor,
            content: text,
            corrections: corrections
        )
        messages.append(message)
        session?.addMessage(message)
    }

    // MARK: - AI Communication
    private func sendTutorGreeting() {
        Task {
            currentEmotion = .happy

            let greeting: String
            switch language {
            case .spanish:
                greeting = "¡Hola! Soy \(language.tutorName), tu tutora de español. ¿Cómo estás hoy? (Hello! I'm \(language.tutorName), your Spanish tutor. How are you today?)"
            case .french:
                greeting = "Bonjour! Je suis \(language.tutorName), votre tuteur de français. Comment allez-vous? (Hello! I'm \(language.tutorName), your French tutor. How are you?)"
            case .german:
                greeting = "Hallo! Ich bin \(language.tutorName), Ihr Deutschlehrer. Wie geht es Ihnen? (Hello! I'm \(language.tutorName), your German tutor. How are you?)"
            case .italian:
                greeting = "Ciao! Sono \(language.tutorName), il tuo insegnante di italiano. Come stai? (Hi! I'm \(language.tutorName), your Italian tutor. How are you?)"
            case .portuguese:
                greeting = "Olá! Sou \(language.tutorName), sua tutora de português. Como você está? (Hello! I'm \(language.tutorName), your Portuguese tutor. How are you?)"
            }

            addTutorMessage(greeting)

            // Speak greeting
            isTutorSpeaking = true
            await speechService.speak(text: getTargetLanguageText(greeting), language: language)
            isTutorSpeaking = false
            currentEmotion = .neutral

            // Award XP for starting
            xpEarned += 5
        }
    }

    private func sendToTutor(_ userMessage: String) {
        Task {
            isProcessing = true
            currentEmotion = .thinking

            do {
                let context = ConversationContext(
                    language: language,
                    level: level,
                    lessonTopic: nil,
                    previousMessages: Array(messages.suffix(10)),
                    userProfile: UserContextProfile(
                        displayName: "User",
                        totalLessons: 0,
                        currentStreak: 1
                    )
                )

                let response = try await openRouter.sendMessage(
                    userMessage: userMessage,
                    context: context
                )

                isProcessing = false

                // Process response
                currentEmotion = response.corrections?.isEmpty == false ? .encouraging : .happy

                // Add tutor message
                addTutorMessage(response.message, corrections: response.corrections)

                // Add suggested flashcards
                if let flashcards = response.suggestedFlashcards {
                    suggestedFlashcards.append(contentsOf: flashcards)
                }

                // Award XP
                let baseXP = 10
                let bonusXP = response.corrections?.isEmpty == true ? 5 : 0
                xpEarned += baseXP + bonusXP

                // Speak response
                isTutorSpeaking = true
                await speechService.speak(text: response.message, language: language)
                isTutorSpeaking = false
                currentEmotion = .neutral

            } catch {
                isProcessing = false
                currentEmotion = .confused

                // Fallback response
                let fallback = getFallbackResponse()
                addTutorMessage(fallback)

                isTutorSpeaking = true
                await speechService.speak(text: fallback, language: language)
                isTutorSpeaking = false
                currentEmotion = .neutral
            }
        }
    }

    // MARK: - Helpers
    private func loadSuggestedPhrases() {
        switch level {
        case .a1:
            suggestedPhrases = getSuggestedPhrasesA1()
        case .a2:
            suggestedPhrases = getSuggestedPhrasesA2()
        default:
            suggestedPhrases = getSuggestedPhrasesB1Plus()
        }
    }

    private func getSuggestedPhrasesA1() -> [String] {
        switch language {
        case .spanish:
            return ["Hola, ¿cómo estás?", "Me llamo...", "No entiendo", "¿Puedes repetir?"]
        case .french:
            return ["Bonjour, comment allez-vous?", "Je m'appelle...", "Je ne comprends pas", "Pouvez-vous répéter?"]
        case .german:
            return ["Hallo, wie geht es Ihnen?", "Ich heiße...", "Ich verstehe nicht", "Können Sie wiederholen?"]
        case .italian:
            return ["Ciao, come stai?", "Mi chiamo...", "Non capisco", "Puoi ripetere?"]
        case .portuguese:
            return ["Olá, como está?", "Eu me chamo...", "Não entendo", "Pode repetir?"]
        }
    }

    private func getSuggestedPhrasesA2() -> [String] {
        switch language {
        case .spanish:
            return ["¿Qué significa...?", "Me gusta...", "Quisiera...", "¿Dónde está...?"]
        case .french:
            return ["Que signifie...?", "J'aime...", "Je voudrais...", "Où est...?"]
        case .german:
            return ["Was bedeutet...?", "Ich mag...", "Ich möchte...", "Wo ist...?"]
        case .italian:
            return ["Cosa significa...?", "Mi piace...", "Vorrei...", "Dov'è...?"]
        case .portuguese:
            return ["O que significa...?", "Eu gosto de...", "Eu gostaria de...", "Onde está...?"]
        }
    }

    private func getSuggestedPhrasesB1Plus() -> [String] {
        switch language {
        case .spanish:
            return ["En mi opinión...", "Creo que...", "Por otro lado...", "Es interesante que..."]
        case .french:
            return ["À mon avis...", "Je pense que...", "D'un autre côté...", "C'est intéressant que..."]
        case .german:
            return ["Meiner Meinung nach...", "Ich denke, dass...", "Andererseits...", "Es ist interessant, dass..."]
        case .italian:
            return ["Secondo me...", "Penso che...", "D'altra parte...", "È interessante che..."]
        case .portuguese:
            return ["Na minha opinião...", "Eu acho que...", "Por outro lado...", "É interessante que..."]
        }
    }

    private func getFallbackResponse() -> String {
        switch language {
        case .spanish:
            return "Perdona, no entendí bien. ¿Puedes repetirlo? (Sorry, I didn't understand. Can you repeat?)"
        case .french:
            return "Pardon, je n'ai pas bien compris. Pouvez-vous répéter? (Sorry, I didn't understand. Can you repeat?)"
        case .german:
            return "Entschuldigung, ich habe nicht verstanden. Können Sie wiederholen? (Sorry, I didn't understand. Can you repeat?)"
        case .italian:
            return "Scusa, non ho capito bene. Puoi ripetere? (Sorry, I didn't understand. Can you repeat?)"
        case .portuguese:
            return "Desculpe, não entendi. Pode repetir? (Sorry, I didn't understand. Can you repeat?)"
        }
    }

    private func getTargetLanguageText(_ text: String) -> String {
        // Extract just the target language portion (before the English translation)
        if let range = text.range(of: "(") {
            return String(text[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
        }
        return text
    }
}
