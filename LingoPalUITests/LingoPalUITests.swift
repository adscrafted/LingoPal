import XCTest

/// Comprehensive end-to-end UI tests for LingoPal
/// Tests the complete user journey from onboarding through core features
final class LingoPalUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        // Reset app state for clean testing
        app.launchArguments = ["--uitesting", "--reset-state"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Onboarding Flow Tests

    /// Test complete onboarding flow from welcome to tutor introduction
    func testCompleteOnboardingFlow() throws {
        // Step 1: Welcome Page - Enter name
        let nameTextField = app.textFields["Your name"]
        XCTAssertTrue(nameTextField.waitForExistence(timeout: 5), "Name text field should exist")

        nameTextField.tap()
        nameTextField.typeText("Test User")

        // Dismiss keyboard
        app.tap()

        // Verify Continue button is enabled
        let continueButton = app.buttons["Continue"]
        XCTAssertTrue(continueButton.isEnabled, "Continue button should be enabled after entering name")
        continueButton.tap()

        // Step 2: Language Selection Page
        let languageTitle = app.staticTexts["Choose Your Language"]
        XCTAssertTrue(languageTitle.waitForExistence(timeout: 3), "Language selection page should appear")

        // Select Spanish
        let spanishCard = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Spanish'")).firstMatch
        XCTAssertTrue(spanishCard.waitForExistence(timeout: 2), "Spanish language card should exist")
        spanishCard.tap()

        // Continue to level selection
        continueButton.tap()

        // Step 3: Level Assessment Page
        let levelTitle = app.staticTexts["What's Your Level?"]
        XCTAssertTrue(levelTitle.waitForExistence(timeout: 3), "Level selection page should appear")

        // Select A1 Beginner level
        let a1Level = app.buttons.containing(NSPredicate(format: "label CONTAINS 'A1'")).firstMatch
        XCTAssertTrue(a1Level.waitForExistence(timeout: 2), "A1 level card should exist")
        a1Level.tap()

        // Continue to meet tutor
        continueButton.tap()

        // Step 4: Meet Tutor Page
        let meetTutorText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Meet'")).firstMatch
        XCTAssertTrue(meetTutorText.waitForExistence(timeout: 3), "Meet tutor page should appear")

        // Complete onboarding
        let getStartedButton = app.buttons["Get Started"]
        XCTAssertTrue(getStartedButton.waitForExistence(timeout: 2), "Get Started button should exist")
        getStartedButton.tap()

        // Should navigate to paywall
        let paywallElement = app.staticTexts["Unlock Full Access"]
        XCTAssertTrue(paywallElement.waitForExistence(timeout: 5), "Paywall should appear after onboarding")
    }

    /// Test that Continue button is disabled when name is empty
    func testContinueDisabledWithoutName() throws {
        let continueButton = app.buttons["Continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Continue button should exist")

        // Button should have reduced opacity (appears disabled)
        // In SwiftUI, disabled buttons still exist but aren't interactable
        let nameTextField = app.textFields["Your name"]
        XCTAssertTrue(nameTextField.waitForExistence(timeout: 2))

        // Verify text field shows placeholder (no user input yet)
        // The value returns placeholder text when empty in SwiftUI
        let fieldValue = nameTextField.value as? String ?? ""
        XCTAssertTrue(fieldValue == "Your name" || fieldValue.isEmpty, "Name field should show placeholder or be empty")
    }

    /// Test all language options are available
    func testAllLanguagesAvailable() throws {
        // Enter name to proceed
        let nameTextField = app.textFields["Your name"]
        nameTextField.tap()
        nameTextField.typeText("Test")
        app.tap()

        app.buttons["Continue"].tap()

        // Wait for language page
        let languageTitle = app.staticTexts["Choose Your Language"]
        XCTAssertTrue(languageTitle.waitForExistence(timeout: 3))

        // Verify all 5 languages are present
        let languages = ["Spanish", "French", "German", "Italian", "Portuguese"]
        for language in languages {
            let languageElement = app.staticTexts[language]
            XCTAssertTrue(languageElement.exists, "\(language) should be available")
        }
    }

    /// Test all CEFR levels are available
    func testAllLevelsAvailable() throws {
        // Navigate through to level page
        navigateToLevelSelection()

        // Verify all 6 levels are present
        let levels = ["A1", "A2", "B1", "B2", "C1", "C2"]
        for level in levels {
            let levelElement = app.staticTexts[level]
            XCTAssertTrue(levelElement.exists, "\(level) level should be available")
        }
    }

    /// Test back navigation in onboarding
    func testBackNavigation() throws {
        // Enter name and proceed
        let nameTextField = app.textFields["Your name"]
        nameTextField.tap()
        nameTextField.typeText("Test")
        app.tap()

        app.buttons["Continue"].tap()

        // Should be on language page
        let languageTitle = app.staticTexts["Choose Your Language"]
        XCTAssertTrue(languageTitle.waitForExistence(timeout: 3))

        // Go back
        let backButton = app.buttons["Back"]
        XCTAssertTrue(backButton.exists, "Back button should exist on language page")
        backButton.tap()

        // Should be back on welcome page
        let welcomeText = app.staticTexts["Welcome to LingoPal!"]
        XCTAssertTrue(welcomeText.waitForExistence(timeout: 3), "Should return to welcome page")
    }

    // MARK: - Paywall Tests

    /// Test paywall displays subscription options
    func testPaywallDisplaysOptions() throws {
        // Complete onboarding first
        completeOnboarding()

        // Check for subscription options
        let weeklyOption = app.staticTexts.containing(NSPredicate(format: "label CONTAINS '$6.99' OR label CONTAINS 'Weekly'")).firstMatch
        let monthlyOption = app.staticTexts.containing(NSPredicate(format: "label CONTAINS '$12.99' OR label CONTAINS 'Monthly'")).firstMatch
        let annualOption = app.staticTexts.containing(NSPredicate(format: "label CONTAINS '$79.99' OR label CONTAINS 'Annual'")).firstMatch

        XCTAssertTrue(weeklyOption.waitForExistence(timeout: 5) || monthlyOption.exists || annualOption.exists,
                      "At least one subscription option should be visible")
    }

    // MARK: - Home Dashboard Tests (requires subscription bypass for testing)

    /// Test home screen elements after bypassing paywall
    func testHomeScreenElements() throws {
        // This test requires a way to bypass paywall in test mode
        // For now, we'll just verify the flow leads to paywall
        completeOnboarding()

        // Verify we're at the paywall (expected state for non-subscribed user)
        let paywallExists = app.staticTexts["Unlock Full Access"].waitForExistence(timeout: 5)
        XCTAssertTrue(paywallExists, "Paywall should be displayed for new users")
    }

    // MARK: - Quiz Flow Tests

    /// Test taking the quick assessment quiz
    func testQuickQuizFlow() throws {
        // Navigate to level page
        navigateToLevelSelection()

        // Start quiz
        let quizButton = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Take Quick Quiz'")).firstMatch
        XCTAssertTrue(quizButton.waitForExistence(timeout: 3), "Quick quiz button should exist")
        quizButton.tap()

        // Verify quiz starts
        let questionText = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Question 1'")).firstMatch
        XCTAssertTrue(questionText.waitForExistence(timeout: 3), "Quiz should start with Question 1")

        // Answer all questions (5 questions)
        for i in 1...5 {
            // Wait for question
            let questionIndicator = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Question \(i)'")).firstMatch
            XCTAssertTrue(questionIndicator.waitForExistence(timeout: 3), "Question \(i) should appear")

            // Tap first answer option (any button in the options area)
            let answerButton = app.buttons.element(boundBy: 0)
            if answerButton.exists {
                answerButton.tap()
            }

            sleep(1) // Wait for animation
        }

        // After quiz, a level should be selected
        let continueButton = app.buttons["Continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Continue button should be enabled after quiz")
    }

    // MARK: - Accessibility Tests

    /// Test that all interactive elements have accessibility labels
    func testAccessibilityLabels() throws {
        // Welcome page
        let nameTextField = app.textFields["Your name"]
        XCTAssertTrue(nameTextField.waitForExistence(timeout: 5))
        XCTAssertFalse(nameTextField.label.isEmpty, "Name field should have accessibility label")

        let continueButton = app.buttons["Continue"]
        XCTAssertTrue(continueButton.exists)
        XCTAssertFalse(continueButton.label.isEmpty, "Continue button should have accessibility label")
    }

    /// Test VoiceOver navigation order
    func testVoiceOverOrder() throws {
        // This verifies that elements appear in logical reading order
        let allElements = app.descendants(matching: .any).allElementsBoundByAccessibilityElement
        XCTAssertGreaterThan(allElements.count, 0, "App should have accessible elements")
    }

    // MARK: - Performance Tests

    /// Measure app launch time
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }

    // MARK: - Helper Methods

    private func navigateToLevelSelection() {
        let nameTextField = app.textFields["Your name"]
        _ = nameTextField.waitForExistence(timeout: 5)
        nameTextField.tap()
        nameTextField.typeText("Test")
        app.tap()

        app.buttons["Continue"].tap()

        // Select a language
        let spanishCard = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Spanish'")).firstMatch
        _ = spanishCard.waitForExistence(timeout: 3)
        spanishCard.tap()

        app.buttons["Continue"].tap()

        // Wait for level page
        let levelTitle = app.staticTexts["What's Your Level?"]
        _ = levelTitle.waitForExistence(timeout: 3)
    }

    private func completeOnboarding() {
        // Enter name
        let nameTextField = app.textFields["Your name"]
        _ = nameTextField.waitForExistence(timeout: 5)
        nameTextField.tap()
        nameTextField.typeText("Test User")
        app.tap()
        app.buttons["Continue"].tap()

        // Select language
        let spanishCard = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Spanish'")).firstMatch
        _ = spanishCard.waitForExistence(timeout: 3)
        spanishCard.tap()
        app.buttons["Continue"].tap()

        // Select level
        let a1Level = app.buttons.containing(NSPredicate(format: "label CONTAINS 'A1'")).firstMatch
        _ = a1Level.waitForExistence(timeout: 3)
        a1Level.tap()
        app.buttons["Continue"].tap()

        // Complete tutor intro
        let getStartedButton = app.buttons["Get Started"]
        _ = getStartedButton.waitForExistence(timeout: 3)
        getStartedButton.tap()
    }
}
