# LingoPal - Learn by Talking

An AI-powered language learning iOS app featuring conversation practice with an AI tutor.

## Features

- **AI Conversation Tutor** - Practice speaking with Gemini 3.1 Flash powered tutor
- **5 Languages** - Spanish, French, German, Italian, Portuguese
- **CEFR Levels** - A1 through C2 with level-appropriate content
- **Speech Recognition** - Real-time transcription of your speech
- **Smart Flashcards** - SM-2 spaced repetition algorithm
- **Progress Tracking** - XP, streaks, and level progression

## Requirements

- iOS 17.0+
- Xcode 15.0+
- OpenRouter API Key (for Gemini 3.1 Flash)

## Setup

1. Clone the repository
2. Open `LingoPal.xcodeproj` in Xcode
3. Set your OpenRouter API key as environment variable:
   ```bash
   export OPENROUTER_API_KEY="your_key_here"
   ```
4. Build and run on device (camera/mic require physical device)

## Architecture

```
LingoPal/
├── App/           # App entry point & state management
├── Core/
│   ├── Models/    # Data models (SwiftData)
│   ├── Services/  # API & system services
│   └── Storage/   # Persistence layer
├── Design/        # Theme, components, animations
├── Features/      # Feature modules (MVVM)
└── Resources/     # Assets & configuration
```

## Subscription Tiers

| Plan | Price | Billing |
|------|-------|---------|
| Weekly | $6.99 | Weekly |
| Monthly | $12.99 | Monthly |
| Annual | $79.99 | Yearly |

## License

Proprietary - All rights reserved.
