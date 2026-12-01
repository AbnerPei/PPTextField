import XCTest

final class KeyboardSmokeTests: XCTestCase {
    @MainActor
    func testDecimalKeyboardEditsSelectAllReplacementAndPaste() {
        let app = XCUIApplication()
        app.launch()

        let price = app.textFields["price"]
        XCTAssertTrue(price.waitForExistence(timeout: 10))
        price.tap()
        price.typeText("12.34")
        XCTAssertEqual(price.value as? String, "12.34")
        XCTAssertEqual(app.staticTexts["accepted"].label, "Accepted: 12.34")

        price.typeText("5")
        XCTAssertEqual(price.value as? String, "12.34")
        XCTAssertEqual(app.staticTexts["accepted"].label, "Accepted: 12.34")

        app.buttons["Select all"].tap()
        price.typeText("7")
        XCTAssertEqual(price.value as? String, "7")
        XCTAssertEqual(app.staticTexts["accepted"].label, "Accepted: 7")

        app.buttons["Paste fixture"].tap()
        XCTAssertEqual(price.value as? String, "34.56")
        XCTAssertEqual(app.staticTexts["accepted"].label, "Accepted: 34.56")

        app.buttons["Paste fixture"].tap()
        XCTAssertEqual(price.value as? String, "34.56")
        XCTAssertEqual(app.staticTexts["accepted"].label, "Accepted: 34.56")
    }
}
