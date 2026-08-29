import XCTest

final class Park_EasyUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    @MainActor
    func testCompleteJourneySupportsCorrectionAndNonHappyResult() throws {
        XCTAssertTrue(app.staticTexts["Scan Parking Sign"].waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(app.buttons["Take Photo"].frame.height, 58)

        app.buttons["Take Photo"].tap()

        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let systemDenyButton = springboard.alerts.buttons["Don’t Allow"]
        if systemDenyButton.waitForExistence(timeout: 3) {
            systemDenyButton.tap()
        }

        let unavailableAlert = app.alerts["Camera Unavailable"]
        let deniedAlert = app.alerts["Camera Access Needed"]
        let recoveryAppeared = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in unavailableAlert.exists || deniedAlert.exists },
            object: nil
        )
        XCTAssertEqual(XCTWaiter.wait(for: [recoveryAppeared], timeout: 5), .completed)

        let recoveryAlert = unavailableAlert.exists ? unavailableAlert : deniedAlert
        XCTAssertTrue(recoveryAlert.buttons["Use Sample Sign"].exists)
        recoveryAlert.buttons["Use Sample Sign"].tap()

        XCTAssertTrue(app.navigationBars["Review"].waitForExistence(timeout: 3))
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Active days'"))
            .firstMatch
            .tap()
        XCTAssertTrue(app.navigationBars["Active days"].waitForExistence(timeout: 3))
        app.buttons["Every day"].tap()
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

        try app.performAccessibilityAudit(for: [
            .hitRegion,
            .sufficientElementDescription,
            .textClipped,
            .trait
        ])
    }
}
