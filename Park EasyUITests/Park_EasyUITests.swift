import XCTest

final class Park_EasyUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    @MainActor
    func testBundledSampleJourneySupportsCorrectionAndNonHappyResult() throws {
        XCTAssertTrue(app.staticTexts["Scan Parking Sign"].waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(app.buttons["Take Photo"].frame.height, 58)

        app.buttons["Choose from Photos"].tap()
        XCTAssertTrue(app.navigationBars["Choose Parking Sign"].waitForExistence(timeout: 3))
        attachScreenshot(named: "Bundled Sign Picker")
        try performCoreAccessibilityAudit()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH '2P Meter'"))
            .firstMatch
            .tap()

        XCTAssertTrue(app.navigationBars["Review"].waitForExistence(timeout: 3))
        attachScreenshot(named: "Selected Sign Review")
        try performCoreAccessibilityAudit()
        XCTAssertTrue(app.buttons.matching(NSPredicate(
            format: "label BEGINSWITH 'Parking type, 2P'"
        )).firstMatch.exists)
        XCTAssertTrue(app.buttons.matching(NSPredicate(
            format: "label CONTAINS 'Meter payment required'"
        )).firstMatch.exists)

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Parking type'"))
            .firstMatch
            .tap()
        XCTAssertTrue(app.navigationBars["Parking type"].waitForExistence(timeout: 3))
        app.buttons["1P"].tap()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Active days'"))
            .firstMatch
            .tap()
        XCTAssertTrue(app.navigationBars["Active days"].waitForExistence(timeout: 3))
        app.buttons["Every day"].tap()

        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Active period'"))
            .firstMatch
            .tap()
        XCTAssertTrue(app.navigationBars["Active period"].waitForExistence(timeout: 3))
        app.buttons["All day"].tap()
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.navigationBars["Arrival"].waitForExistence(timeout: 3))
        app.buttons["Continue"].tap()

        XCTAssertTrue(app.navigationBars["Duration"].waitForExistence(timeout: 3))
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH '2 hr'"))
            .firstMatch
            .tap()
        app.buttons["Check Parking"].tap()

        XCTAssertTrue(app.staticTexts["You cannot park here"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Your planned stay exceeds the 1-hour limit."].exists)
        app.buttons["Scan Another Sign"].tap()

        XCTAssertTrue(app.staticTexts["Scan Parking Sign"].waitForExistence(timeout: 3))
    }

    @MainActor
    func testCaptureScreenPassesCoreAccessibilityAudit() throws {
        XCTAssertTrue(app.staticTexts["Scan Parking Sign"].waitForExistence(timeout: 5))
        attachScreenshot(named: "Empty Capture Frame")

        try performCoreAccessibilityAudit()
    }

    private func performCoreAccessibilityAudit() throws {
        try app.performAccessibilityAudit(for: [
            .hitRegion,
            .sufficientElementDescription,
            .textClipped,
            .trait
        ])
    }

    private func attachScreenshot(named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
