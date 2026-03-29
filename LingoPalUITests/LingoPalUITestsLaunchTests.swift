import XCTest

/// Launch tests for capturing screenshots during UI testing
final class LingoPalUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Test app launch and capture screenshot for App Store
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launch()

        // Take screenshot of launch screen
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Capture onboarding welcome screenshot
    func testCaptureWelcomeScreen() throws {
        let app = XCUIApplication()
        app.launch()

        // Wait for welcome screen to fully load
        let welcomeText = app.staticTexts["Welcome to LingoPal!"]
        _ = welcomeText.waitForExistence(timeout: 5)

        sleep(1) // Wait for animations

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "01_Welcome_Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Capture language selection screenshot
    func testCaptureLanguageSelection() throws {
        let app = XCUIApplication()
        app.launch()

        // Enter name and proceed
        let nameTextField = app.textFields["Your name"]
        _ = nameTextField.waitForExistence(timeout: 5)
        nameTextField.tap()
        nameTextField.typeText("Alex")
        app.tap()

        app.buttons["Continue"].tap()

        // Wait for language page
        let languageTitle = app.staticTexts["Choose Your Language"]
        _ = languageTitle.waitForExistence(timeout: 3)

        sleep(1)

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "02_Language_Selection"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Capture level selection screenshot
    func testCaptureLevelSelection() throws {
        let app = XCUIApplication()
        app.launch()

        // Navigate through onboarding
        let nameTextField = app.textFields["Your name"]
        _ = nameTextField.waitForExistence(timeout: 5)
        nameTextField.tap()
        nameTextField.typeText("Alex")
        app.tap()
        app.buttons["Continue"].tap()

        // Select Spanish
        let spanishCard = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Spanish'")).firstMatch
        _ = spanishCard.waitForExistence(timeout: 3)
        spanishCard.tap()
        app.buttons["Continue"].tap()

        // Wait for level page
        let levelTitle = app.staticTexts["What's Your Level?"]
        _ = levelTitle.waitForExistence(timeout: 3)

        sleep(1)

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "03_Level_Selection"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Capture meet tutor screenshot
    func testCaptureMeetTutor() throws {
        let app = XCUIApplication()
        app.launch()

        // Navigate through onboarding
        let nameTextField = app.textFields["Your name"]
        _ = nameTextField.waitForExistence(timeout: 5)
        nameTextField.tap()
        nameTextField.typeText("Alex")
        app.tap()
        app.buttons["Continue"].tap()

        // Select Spanish
        let spanishCard = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Spanish'")).firstMatch
        _ = spanishCard.waitForExistence(timeout: 3)
        spanishCard.tap()
        app.buttons["Continue"].tap()

        // Select A1
        let a1Level = app.buttons.containing(NSPredicate(format: "label CONTAINS 'A1'")).firstMatch
        _ = a1Level.waitForExistence(timeout: 3)
        a1Level.tap()
        app.buttons["Continue"].tap()

        // Wait for meet tutor page
        sleep(2) // Wait for animations

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "04_Meet_Tutor"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Capture paywall screenshot
    func testCapturePaywall() throws {
        let app = XCUIApplication()
        app.launch()

        // Complete onboarding
        let nameTextField = app.textFields["Your name"]
        _ = nameTextField.waitForExistence(timeout: 5)
        nameTextField.tap()
        nameTextField.typeText("Alex")
        app.tap()
        app.buttons["Continue"].tap()

        let spanishCard = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Spanish'")).firstMatch
        _ = spanishCard.waitForExistence(timeout: 3)
        spanishCard.tap()
        app.buttons["Continue"].tap()

        let a1Level = app.buttons.containing(NSPredicate(format: "label CONTAINS 'A1'")).firstMatch
        _ = a1Level.waitForExistence(timeout: 3)
        a1Level.tap()
        app.buttons["Continue"].tap()

        let getStartedButton = app.buttons["Get Started"]
        _ = getStartedButton.waitForExistence(timeout: 3)
        getStartedButton.tap()

        // Wait for paywall
        sleep(2)

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "05_Paywall"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
