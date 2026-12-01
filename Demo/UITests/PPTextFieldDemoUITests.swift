import XCTest

final class PPTextFieldDemoUITests: XCTestCase {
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

        app.buttons["Paste valid sample"].tap()
        XCTAssertEqual(price.value as? String, "34.56")
        XCTAssertEqual(app.staticTexts["accepted"].label, "Accepted: 34.56")

        app.buttons["Paste invalid sample"].tap()
        XCTAssertEqual(price.value as? String, "34.56")
        XCTAssertEqual(app.staticTexts["accepted"].label, "Accepted: 34.56")

        app.buttons["Done editing"].tap()
        let samples = app.scrollViews["examples"]
        let nickname = app.textFields["nickname"]
        nickname.tap()
        nickname.typeText("Ab_!")
        XCTAssertEqual(nickname.value as? String, "Ab_")
        XCTAssertEqual(app.staticTexts["nickname-feedback"].label, "Accepted: Ab_")
        nickname.typeText("\n")
        XCTAssertEqual(app.staticTexts["nickname-feedback"].label, "Return: Ab_")

        let code = app.textFields["code"]
        samples.swipeUp()
        code.tap()
        code.typeText("1234567")
        XCTAssertEqual(code.value as? String, "123456")
        app.buttons["Done editing"].tap()

        let phone = app.textFields["phone"]
        phone.tap()
        phone.typeText("138001380001")
        XCTAssertEqual(phone.value as? String, "13800138000")
        app.buttons["Done editing"].tap()

        let password = app.secureTextFields["password"]
        samples.swipeUp()
        password.tap()
        password.typeText("Ab1!")
        XCTAssertEqual(app.staticTexts["password-feedback"].label, "Accepted: 4 characters")
    }
}
