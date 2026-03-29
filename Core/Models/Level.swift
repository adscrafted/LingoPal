import Foundation

// MARK: - CEFR Levels
enum CEFRLevel: String, CaseIterable, Codable, Comparable {
    case a1 = "A1"
    case a2 = "A2"
    case b1 = "B1"
    case b2 = "B2"
    case c1 = "C1"
    case c2 = "C2"

    var displayName: String {
        switch self {
        case .a1: return "Beginner"
        case .a2: return "Elementary"
        case .b1: return "Intermediate"
        case .b2: return "Upper Intermediate"
        case .c1: return "Advanced"
        case .c2: return "Mastery"
        }
    }

    var description: String {
        switch self {
        case .a1:
            return "You can understand and use basic phrases for everyday needs."
        case .a2:
            return "You can communicate in simple, routine tasks and describe your background."
        case .b1:
            return "You can deal with most situations while traveling and describe experiences."
        case .b2:
            return "You can interact fluently with native speakers and understand complex texts."
        case .c1:
            return "You can use the language flexibly for social and professional purposes."
        case .c2:
            return "You can understand virtually everything and express yourself spontaneously."
        }
    }

    var shortDescription: String {
        switch self {
        case .a1: return "Basic phrases & greetings"
        case .a2: return "Simple conversations"
        case .b1: return "Travel & experiences"
        case .b2: return "Fluent discussions"
        case .c1: return "Professional fluency"
        case .c2: return "Native-like mastery"
        }
    }

    var requiredXP: Int {
        switch self {
        case .a1: return 500
        case .a2: return 1000
        case .b1: return 2000
        case .b2: return 4000
        case .c1: return 8000
        case .c2: return 16000
        }
    }

    var cumulativeXP: Int {
        switch self {
        case .a1: return 0
        case .a2: return 500
        case .b1: return 1500
        case .b2: return 3500
        case .c1: return 7500
        case .c2: return 15500
        }
    }

    var nextLevel: CEFRLevel? {
        switch self {
        case .a1: return .a2
        case .a2: return .b1
        case .b1: return .b2
        case .b2: return .c1
        case .c1: return .c2
        case .c2: return nil
        }
    }

    var lessonTopics: [LessonTopic] {
        switch self {
        case .a1:
            return [
                LessonTopic(title: "Greetings & Introductions", icon: "hand.wave.fill"),
                LessonTopic(title: "Numbers & Time", icon: "clock.fill"),
                LessonTopic(title: "Basic Questions", icon: "questionmark.circle.fill"),
                LessonTopic(title: "Daily Routines", icon: "sun.max.fill"),
                LessonTopic(title: "Colors & Objects", icon: "paintpalette.fill"),
                LessonTopic(title: "Family Members", icon: "person.3.fill")
            ]
        case .a2:
            return [
                LessonTopic(title: "Shopping & Restaurants", icon: "cart.fill"),
                LessonTopic(title: "Directions & Travel", icon: "map.fill"),
                LessonTopic(title: "Weather & Seasons", icon: "cloud.sun.fill"),
                LessonTopic(title: "Hobbies & Interests", icon: "star.fill"),
                LessonTopic(title: "Health & Body", icon: "heart.fill"),
                LessonTopic(title: "Work & School", icon: "briefcase.fill")
            ]
        case .b1:
            return [
                LessonTopic(title: "Opinions & Preferences", icon: "bubble.left.and.bubble.right.fill"),
                LessonTopic(title: "Past Experiences", icon: "clock.arrow.circlepath"),
                LessonTopic(title: "Future Plans", icon: "calendar.badge.plus"),
                LessonTopic(title: "Comparisons", icon: "arrow.left.arrow.right"),
                LessonTopic(title: "Storytelling", icon: "book.fill"),
                LessonTopic(title: "Making Arrangements", icon: "calendar.badge.clock")
            ]
        case .b2:
            return [
                LessonTopic(title: "Abstract Topics", icon: "brain.head.profile"),
                LessonTopic(title: "News & Current Events", icon: "newspaper.fill"),
                LessonTopic(title: "Professional Contexts", icon: "person.crop.rectangle.stack.fill"),
                LessonTopic(title: "Idioms & Expressions", icon: "quote.bubble.fill"),
                LessonTopic(title: "Debates & Arguments", icon: "person.2.wave.2.fill"),
                LessonTopic(title: "Cultural Topics", icon: "globe.europe.africa.fill")
            ]
        case .c1:
            return [
                LessonTopic(title: "Complex Negotiations", icon: "person.line.dotted.person.fill"),
                LessonTopic(title: "Nuanced Emotions", icon: "heart.text.square.fill"),
                LessonTopic(title: "Humor & Sarcasm", icon: "face.smiling.inverse"),
                LessonTopic(title: "Technical Discussions", icon: "gearshape.2.fill"),
                LessonTopic(title: "Literature & Arts", icon: "books.vertical.fill"),
                LessonTopic(title: "Philosophy & Ethics", icon: "lightbulb.fill")
            ]
        case .c2:
            return [
                LessonTopic(title: "Native Conversations", icon: "person.wave.2.fill"),
                LessonTopic(title: "Regional Dialects", icon: "map.circle.fill"),
                LessonTopic(title: "Slang & Colloquialisms", icon: "text.bubble.fill"),
                LessonTopic(title: "Literary Discussion", icon: "text.book.closed.fill"),
                LessonTopic(title: "Academic Discourse", icon: "graduationcap.fill"),
                LessonTopic(title: "Mastery Challenges", icon: "trophy.fill")
            ]
        }
    }

    static func < (lhs: CEFRLevel, rhs: CEFRLevel) -> Bool {
        let order: [CEFRLevel] = [.a1, .a2, .b1, .b2, .c1, .c2]
        guard let lhsIndex = order.firstIndex(of: lhs),
              let rhsIndex = order.firstIndex(of: rhs) else {
            return false
        }
        return lhsIndex < rhsIndex
    }
}

// MARK: - Lesson Topic
struct LessonTopic: Identifiable, Codable {
    let id: UUID
    let title: String
    let icon: String

    init(id: UUID = UUID(), title: String, icon: String) {
        self.id = id
        self.title = title
        self.icon = icon
    }
}

// MARK: - Assessment Question
struct AssessmentQuestion: Identifiable {
    let id: UUID
    let level: CEFRLevel
    let question: String
    let options: [String]
    let correctAnswer: Int
    let language: Language

    init(id: UUID = UUID(), level: CEFRLevel, question: String, options: [String], correctAnswer: Int, language: Language) {
        self.id = id
        self.level = level
        self.question = question
        self.options = options
        self.correctAnswer = correctAnswer
        self.language = language
    }
}

// MARK: - Assessment Questions Generator
struct AssessmentGenerator {
    static func questions(for language: Language) -> [AssessmentQuestion] {
        switch language {
        case .spanish:
            return spanishQuestions()
        case .french:
            return frenchQuestions()
        case .german:
            return germanQuestions()
        case .italian:
            return italianQuestions()
        case .portuguese:
            return portugueseQuestions()
        }
    }

    private static func spanishQuestions() -> [AssessmentQuestion] {
        [
            AssessmentQuestion(
                level: .a1,
                question: "How do you say 'Hello' in Spanish?",
                options: ["Adiós", "Hola", "Gracias", "Por favor"],
                correctAnswer: 1,
                language: .spanish
            ),
            AssessmentQuestion(
                level: .a1,
                question: "What does 'Buenos días' mean?",
                options: ["Good night", "Good morning", "Goodbye", "Thank you"],
                correctAnswer: 1,
                language: .spanish
            ),
            AssessmentQuestion(
                level: .a2,
                question: "Complete: 'Yo _____ estudiante'",
                options: ["es", "soy", "está", "son"],
                correctAnswer: 1,
                language: .spanish
            ),
            AssessmentQuestion(
                level: .b1,
                question: "Which sentence is correct?",
                options: [
                    "Ayer yo fui al cine",
                    "Ayer yo ir al cine",
                    "Ayer yo voy al cine",
                    "Ayer yo ido al cine"
                ],
                correctAnswer: 0,
                language: .spanish
            ),
            AssessmentQuestion(
                level: .b2,
                question: "What does 'echar de menos' mean?",
                options: ["To throw away", "To miss someone", "To add less", "To be wrong"],
                correctAnswer: 1,
                language: .spanish
            )
        ]
    }

    private static func frenchQuestions() -> [AssessmentQuestion] {
        [
            AssessmentQuestion(
                level: .a1,
                question: "How do you say 'Thank you' in French?",
                options: ["Bonjour", "Au revoir", "Merci", "S'il vous plaît"],
                correctAnswer: 2,
                language: .french
            ),
            AssessmentQuestion(
                level: .a1,
                question: "What does 'Comment allez-vous?' mean?",
                options: ["What's your name?", "How are you?", "Where are you from?", "How old are you?"],
                correctAnswer: 1,
                language: .french
            ),
            AssessmentQuestion(
                level: .a2,
                question: "Complete: 'Je _____ français'",
                options: ["suis", "parle", "ai", "fait"],
                correctAnswer: 1,
                language: .french
            ),
            AssessmentQuestion(
                level: .b1,
                question: "Which is the correct passé composé?",
                options: [
                    "J'ai allé au marché",
                    "Je suis allé au marché",
                    "J'allais au marché",
                    "Je vais au marché"
                ],
                correctAnswer: 1,
                language: .french
            ),
            AssessmentQuestion(
                level: .b2,
                question: "What does 'avoir le cafard' mean?",
                options: ["To have a cockroach", "To be depressed", "To drink coffee", "To be hungry"],
                correctAnswer: 1,
                language: .french
            )
        ]
    }

    private static func germanQuestions() -> [AssessmentQuestion] {
        [
            AssessmentQuestion(
                level: .a1,
                question: "How do you say 'Good day' in German?",
                options: ["Auf Wiedersehen", "Guten Tag", "Danke", "Bitte"],
                correctAnswer: 1,
                language: .german
            ),
            AssessmentQuestion(
                level: .a1,
                question: "What does 'Wie heißen Sie?' mean?",
                options: ["How are you?", "What's your name?", "Where do you live?", "How old are you?"],
                correctAnswer: 1,
                language: .german
            ),
            AssessmentQuestion(
                level: .a2,
                question: "Complete: 'Ich _____ Deutsch'",
                options: ["bin", "habe", "spreche", "gehe"],
                correctAnswer: 2,
                language: .german
            ),
            AssessmentQuestion(
                level: .b1,
                question: "Which sentence uses correct word order?",
                options: [
                    "Gestern ich bin zum Arzt gegangen",
                    "Gestern bin ich zum Arzt gegangen",
                    "Ich gestern bin zum Arzt gegangen",
                    "Zum Arzt gestern ich bin gegangen"
                ],
                correctAnswer: 1,
                language: .german
            ),
            AssessmentQuestion(
                level: .b2,
                question: "What does 'ins Fettnäpfchen treten' mean?",
                options: ["To step on fat", "To make a faux pas", "To eat too much", "To walk slowly"],
                correctAnswer: 1,
                language: .german
            )
        ]
    }

    private static func italianQuestions() -> [AssessmentQuestion] {
        [
            AssessmentQuestion(
                level: .a1,
                question: "How do you say 'Goodbye' in Italian?",
                options: ["Ciao", "Grazie", "Arrivederci", "Prego"],
                correctAnswer: 2,
                language: .italian
            ),
            AssessmentQuestion(
                level: .a1,
                question: "What does 'Come stai?' mean?",
                options: ["What's your name?", "How are you?", "Where are you?", "What time is it?"],
                correctAnswer: 1,
                language: .italian
            ),
            AssessmentQuestion(
                level: .a2,
                question: "Complete: 'Io _____ italiano'",
                options: ["sono", "parlo", "ho", "faccio"],
                correctAnswer: 1,
                language: .italian
            ),
            AssessmentQuestion(
                level: .b1,
                question: "Which is the correct passato prossimo?",
                options: [
                    "Io ho andato al cinema",
                    "Io sono andato al cinema",
                    "Io andavo al cinema",
                    "Io vado al cinema"
                ],
                correctAnswer: 1,
                language: .italian
            ),
            AssessmentQuestion(
                level: .b2,
                question: "What does 'in bocca al lupo' mean?",
                options: ["In the wolf's mouth", "Good luck", "Be careful", "Run away"],
                correctAnswer: 1,
                language: .italian
            )
        ]
    }

    private static func portugueseQuestions() -> [AssessmentQuestion] {
        [
            AssessmentQuestion(
                level: .a1,
                question: "How do you say 'Please' in Portuguese?",
                options: ["Obrigado", "Por favor", "Desculpe", "Olá"],
                correctAnswer: 1,
                language: .portuguese
            ),
            AssessmentQuestion(
                level: .a1,
                question: "What does 'Bom dia' mean?",
                options: ["Good night", "Good morning", "Goodbye", "Good afternoon"],
                correctAnswer: 1,
                language: .portuguese
            ),
            AssessmentQuestion(
                level: .a2,
                question: "Complete: 'Eu _____ português'",
                options: ["sou", "falo", "tenho", "estou"],
                correctAnswer: 1,
                language: .portuguese
            ),
            AssessmentQuestion(
                level: .b1,
                question: "Which sentence is correct?",
                options: [
                    "Ontem eu fui ao cinema",
                    "Ontem eu ir ao cinema",
                    "Ontem eu vou ao cinema",
                    "Ontem eu ido ao cinema"
                ],
                correctAnswer: 0,
                language: .portuguese
            ),
            AssessmentQuestion(
                level: .b2,
                question: "What does 'estar com a pulga atrás da orelha' mean?",
                options: ["To have a flea", "To be suspicious", "To be itchy", "To be tired"],
                correctAnswer: 1,
                language: .portuguese
            )
        ]
    }
}
