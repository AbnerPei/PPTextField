#if canImport(UIKit)
import UIKit
import XCTest
import PPTextField

final class PPTextFieldUIKitTests: XCTestCase {
    @MainActor
    func testSettledChangesRejectInvalidTextAndKeepDelegate() {
        let field = PPTextField(frame: .zero)
        let delegate = SampleDelegate()
        field.delegate = delegate
        field.rules = .init(mode: .decimal())
        XCTAssertTrue(field.setValidatedText("12.34"))

        var values: [String] = []
        field.onTextChanged = { values.append($0.text ?? "") }
        field.text = "12.345"
        field.sendActions(for: .editingChanged)
        XCTAssertEqual(field.text, "12.34")
        XCTAssertTrue(values.isEmpty)

        // UIKit 已完成全选替换后的文本。
        field.text = "7"
        field.sendActions(for: .editingChanged)
        field.sendActions(for: .editingChanged)
        XCTAssertEqual(values, ["7"])
        XCTAssertTrue(field.delegate === delegate)
    }

    @MainActor
    func testValidatedAssignmentAndCallbacks() {
        let field = PPTextField(frame: .zero)
        field.rules = .init(mode: .digits)
        var observed: [String] = []
        field.onTextChanged = { _ in observed.append("changed") }
        field.onEditingEnded = { _ in observed.append("ended") }
        field.onReturn = { _ in observed.append("return") }
        XCTAssertFalse(field.setValidatedText("a", notify: true))
        XCTAssertTrue(field.setValidatedText("12", notify: true))
        field.sendActions(for: .editingDidEndOnExit)
        field.sendActions(for: .editingDidEnd)
        XCTAssertEqual(observed, ["changed", "return", "ended"])
    }
}

private final class SampleDelegate: NSObject, UITextFieldDelegate {}
#endif
