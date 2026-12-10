import XCTest

final class TodoTrackerUITests: XCTestCase {
    func testAddCompleteFilterAndDelete() {
        let app = XCUIApplication()
        app.launch()

        let draft = app.textFields["task-draft"]
        XCTAssertTrue(draft.waitForExistence(timeout: 5))
        draft.tap()
        draft.typeText("Buy milk")
        app.buttons["add-task"].tap()

        let title = app.staticTexts["task-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 2))
        XCTAssertEqual(title.label, "Buy milk")

        app.buttons["Mark done"].tap()
        XCTAssertTrue(app.staticTexts["No open tasks"].waitForExistence(timeout: 2))

        app.segmentedControls["task-filter"].buttons["Done"].tap()
        XCTAssertTrue(title.waitForExistence(timeout: 2))
        XCTAssertEqual(title.label, "Buy milk")

        let keyboardDone = app.keyboards.buttons["Done"]
        if keyboardDone.exists {
            keyboardDone.tap()
        }

        title.swipeLeft()
        app.buttons["Delete"].tap()
        XCTAssertTrue(app.staticTexts["No finished tasks"].waitForExistence(timeout: 2))
    }
}
