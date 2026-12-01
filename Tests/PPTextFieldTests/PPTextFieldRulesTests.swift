import XCTest
@testable import PPTextField

final class PPTextFieldRulesTests: XCTestCase {
    func testChineseMobileNumberLimitsInputButDoesNotValidateNumber() {
        let rules = PPTextFieldRules(mode: .phone)
        XCTAssertTrue(rules.accepts("13800138000"))
        XCTAssertTrue(rules.accepts("138"))
        XCTAssertFalse(rules.accepts("138001380000"))
        XCTAssertFalse(rules.accepts("+86138"))
        XCTAssertFalse(rules.accepts("１３８"))
    }

    func testDecimalAcceptsIntermediateValuesAndSelectAllReplacement() {
        let rules = PPTextFieldRules(mode: .decimal())
        for text in ["", "0", "0.", "12.34", "7", "00.10"] {
            XCTAssertTrue(rules.accepts(text), text)
        }
        for text in [".5", "1.234", "1..2", "-1", "1,23", "1e2"] {
            XCTAssertFalse(rules.accepts(text), text)
        }
    }

    func testDecimalSeparatorAndFractionLimitAreConfigurable() {
        let rules = PPTextFieldRules(mode: .decimal(fractionDigits: 1, allowsLeadingSeparator: true, separator: ","))
        XCTAssertTrue(rules.accepts(",5"))
        XCTAssertFalse(rules.accepts("0,50"))
        XCTAssertFalse(rules.accepts("0.5"))
        XCTAssertFalse(PPTextFieldRules(mode: .decimal(fractionDigits: 0)).accepts("0."))
        XCTAssertFalse(PPTextFieldRules(mode: .decimal(separator: "2")).accepts("2"))
    }

    func testGraphemeBasedLength() {
        let one = PPTextFieldRules(maximumLength: 1)
        XCTAssertTrue(one.accepts("👩🏽‍💻"))
        XCTAssertTrue(one.accepts("e\u{301}"))
        XCTAssertFalse(one.accepts("中文"))

        let weighted = PPTextFieldRules(maximumLength: 3, lengthCounting: .nonASCIIAsTwo)
        XCTAssertTrue(weighted.accepts("中a"))
        XCTAssertFalse(weighted.accepts("中文"))
        XCTAssertTrue(PPTextFieldRules(maximumLength: -1).accepts(""))
    }

    func testAllowListAndDenyList() {
        var rules = PPTextFieldRules(allowsSpecialCharacters: false, additionalAllowedCharacters: ["_"])
        XCTAssertTrue(rules.accepts("中文_A1"))
        XCTAssertFalse(rules.accepts("A!"))
        rules.disallowedCharacters = ["_"]
        XCTAssertFalse(rules.accepts("A_"))

        let password = PPTextFieldRules(mode: .password, additionalAllowedCharacters: ["!"])
        XCTAssertTrue(password.accepts("A1!"))
        XCTAssertFalse(password.accepts("中文"))
        XCTAssertFalse(password.accepts("A_"))
    }
}
