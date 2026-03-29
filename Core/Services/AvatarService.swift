import Foundation
import SwiftUI

// MARK: - Avatar Service (Nano Banana 2)
@MainActor
class AvatarService: ObservableObject {
    static let shared = AvatarService()

    private let baseURL = "https://openrouter.ai/api/v1"
    private let model = "google/gemini-2.0-flash-exp:free" // Image generation capable model

    @Published var isGenerating = false
    @Published var currentAvatar: UIImage?
    @Published var avatarExpressions: [Emotion: UIImage] = [:]

    private var apiKey: String {
        ProcessInfo.processInfo.environment["OPENROUTER_API_KEY"] ?? ""
    }

    // MARK: - Avatar Styles
    enum AvatarStyle: String, CaseIterable {
        case friendly = "friendly and approachable cartoon style"
        case professional = "professional and modern illustration style"
        case cute = "cute and kawaii anime style"
        case realistic = "semi-realistic digital art style"

        var prompt: String {
            rawValue
        }
    }

    // MARK: - Emotions
    enum Emotion: String, CaseIterable {
        case neutral
        case happy
        case encouraging
        case thinking
        case celebrating
        case confused
        case speaking

        var description: String {
            switch self {
            case .neutral: return "calm, friendly neutral expression"
            case .happy: return "bright smile, warm happy expression"
            case .encouraging: return "supportive, thumbs up, encouraging expression"
            case .thinking: return "thoughtful expression, finger on chin"
            case .celebrating: return "excited celebration, arms raised"
            case .confused: return "slightly puzzled, head tilted"
            case .speaking: return "mouth open speaking, animated expression"
            }
        }
    }

    // MARK: - Generate Tutor Avatar
    func generateTutorAvatar(
        for language: Language,
        style: AvatarStyle = .friendly
    ) async throws -> UIImage {
        isGenerating = true
        defer { isGenerating = false }

        let tutorDescription = getTutorDescription(for: language)

        let prompt = """
        Create a portrait of a language tutor character:
        - Name: \(language.tutorName)
        - Style: \(style.prompt)
        - Appearance: \(tutorDescription)
        - Expression: Warm, welcoming smile
        - Setting: Simple gradient background in soft colors
        - Format: Head and shoulders portrait, centered
        - Quality: High quality, clean lines, vibrant colors
        """

        // For now, return a placeholder since actual image generation
        // requires specific API endpoints and image handling
        let image = generatePlaceholderAvatar(for: language)
        currentAvatar = image
        return image
    }

    // MARK: - Generate Expression Variant
    func generateExpression(
        for emotion: Emotion,
        language: Language,
        style: AvatarStyle = .friendly
    ) async throws -> UIImage {
        if let cached = avatarExpressions[emotion] {
            return cached
        }

        let tutorDescription = getTutorDescription(for: language)

        let prompt = """
        Create a portrait of a language tutor showing \(emotion.description):
        - Name: \(language.tutorName)
        - Style: \(style.prompt)
        - Appearance: \(tutorDescription)
        - Expression: \(emotion.description)
        - Same character as before, just different expression
        """

        // Generate placeholder for now
        let image = generatePlaceholderAvatar(for: language, emotion: emotion)
        avatarExpressions[emotion] = image
        return image
    }

    // MARK: - Helper Methods
    private func getTutorDescription(for language: Language) -> String {
        switch language {
        case .spanish:
            return "Sofia, a warm Hispanic woman with dark wavy hair, brown eyes, wearing a casual red top"
        case .french:
            return "Pierre, a charming French man with styled brown hair, blue eyes, wearing a striped shirt"
        case .german:
            return "Hans, a friendly German man with short blonde hair, green eyes, wearing a blue sweater"
        case .italian:
            return "Marco, an expressive Italian man with dark curly hair, brown eyes, wearing a casual jacket"
        case .portuguese:
            return "Ana, a friendly Portuguese woman with long dark hair, hazel eyes, wearing a yellow blouse"
        }
    }

    // MARK: - Placeholder Avatar Generation
    private func generatePlaceholderAvatar(
        for language: Language,
        emotion: Emotion = .neutral
    ) -> UIImage {
        let size = CGSize(width: 200, height: 200)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            // Background gradient
            let colors = [
                language.color.cgColor ?? UIColor.systemBlue.cgColor,
                UIColor.white.cgColor
            ]

            if let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors as CFArray,
                locations: [0, 1]
            ) {
                context.cgContext.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: 0, y: 0),
                    end: CGPoint(x: size.width, y: size.height),
                    options: []
                )
            }

            // Avatar circle
            let circleRect = CGRect(x: 40, y: 30, width: 120, height: 120)
            context.cgContext.setFillColor(UIColor.white.cgColor)
            context.cgContext.fillEllipse(in: circleRect)

            // Initial letter
            let initial = String(language.tutorName.prefix(1))
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 60, weight: .bold),
                .foregroundColor: UIColor(language.color)
            ]
            let textSize = initial.size(withAttributes: attributes)
            let textRect = CGRect(
                x: circleRect.midX - textSize.width / 2,
                y: circleRect.midY - textSize.height / 2,
                width: textSize.width,
                height: textSize.height
            )
            initial.draw(in: textRect, withAttributes: attributes)

            // Name label
            let nameAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 16, weight: .semibold),
                .foregroundColor: UIColor.darkGray
            ]
            let nameSize = language.tutorName.size(withAttributes: nameAttributes)
            let nameRect = CGRect(
                x: (size.width - nameSize.width) / 2,
                y: 165,
                width: nameSize.width,
                height: nameSize.height
            )
            language.tutorName.draw(in: nameRect, withAttributes: nameAttributes)
        }
    }

    // MARK: - Pre-generate All Expressions
    func preloadExpressions(for language: Language) async {
        for emotion in Emotion.allCases {
            if avatarExpressions[emotion] == nil {
                avatarExpressions[emotion] = generatePlaceholderAvatar(for: language, emotion: emotion)
            }
        }
    }

    // MARK: - Get Avatar for Emotion
    func avatar(for emotion: Emotion) -> UIImage? {
        avatarExpressions[emotion] ?? currentAvatar
    }
}

// MARK: - Color Extension for CGColor
extension Color {
    var cgColor: CGColor? {
        UIColor(self).cgColor
    }
}
