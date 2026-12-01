import XCTest

final class KeyboardSmokeTests: XCTestCase {
    @MainActor
    func testDecimalRollsBackASystemKeyboardEditAndReportsAcceptedValue() {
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
    }
}
