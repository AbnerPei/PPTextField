#if canImport(UIKit)
import UIKit
import XCTest
import PPTextField

final class PPTextFieldUIKitTests: XCTestCase {
    @MainActor
    func testSettledChangesRejectInvalidTextAndKeepDelegate() throws {
        let field = PPTextField(frame: .zero)
        let delegate = SampleDelegate()
        field.delegate = delegate
        field.rules = .init(mode: .decimal())
        XCTAssertTrue(field.setValidatedText("12.34"))

        var values: [String] = []
        field.onTextChanged = { values.append($0.text ?? "") }
        field.text = "12.345"
        try invokeRegisteredAction(.editingChanged, on: field)
        XCTAssertEqual(field.text, "12.34")
        XCTAssertTrue(values.isEmpty)

        // UIKit 已完成全选替换后的文本。
        field.text = "7"
        try invokeRegisteredAction(.editingChanged, on: field)
        try invokeRegisteredAction(.editingChanged, on: field)
        XCTAssertEqual(values, ["7"])
        XCTAssertTrue(field.delegate === delegate)
    }

    @MainActor
    func testValidatedAssignmentAndCallbacks() throws {
        let field = PPTextField(frame: .zero)
        field.rules = .init(mode: .digits)
        var observed: [String] = []
        field.onTextChanged = { _ in observed.append("changed") }
        field.onEditingEnded = { _ in observed.append("ended") }
        field.onReturn = { _ in observed.append("return") }
        XCTAssertFalse(field.setValidatedText("a", notify: true))
        XCTAssertTrue(field.setValidatedText("12", notify: true))
        try invokeRegisteredAction(.editingDidEndOnExit, on: field)
        try invokeRegisteredAction(.editingDidEnd, on: field)
        XCTAssertEqual(observed, ["changed", "return", "ended"])
    }

    @MainActor
    func testMarkedTextDefersValidationUntilUnmark() throws {
        let field = ComposingTextField(frame: .zero)
        field.rules = .init(maximumLength: 1)
        XCTAssertTrue(field.setValidatedText("甲"))
        var values: [String] = []
        field.onTextChanged = { values.append($0.text ?? "") }

        field.isComposing = true
        field.text = "zhong"
        XCTAssertNotNil(field.markedTextRange)
        try invokeRegisteredAction(.editingChanged, on: field)
        XCTAssertFalse(field.setValidatedText("乙", notify: true))
        XCTAssertEqual(field.text, "zhong")
        XCTAssertTrue(values.isEmpty)

        field.text = "中"
        try invokeRegisteredAction(.editingChanged, on: field)
        XCTAssertTrue(values.isEmpty)
        field.unmarkText()
        try invokeRegisteredAction(.editingChanged, on: field)
        XCTAssertEqual(field.text, "中")
        XCTAssertEqual(values, ["中"])

        field.isComposing = true
        field.text = "中文"
        try invokeRegisteredAction(.editingChanged, on: field)
        XCTAssertEqual(field.text, "中文")
        field.unmarkText()
        XCTAssertEqual(field.text, "中")
        XCTAssertEqual(values, ["中"])
    }

    @MainActor
    func testChangingRulesInvalidatesPreviouslyAcceptedValue() {
        let field = PPTextField(frame: .zero)
        XCTAssertTrue(field.setValidatedText("a1"))
        field.rules = .init(mode: .digits)
        XCTAssertEqual(field.text, "")
        XCTAssertFalse(field.setValidatedText("a1"))
        XCTAssertTrue(field.setValidatedText("12"))
        XCTAssertEqual(field.text, "12")
    }

    @MainActor
    private func invokeRegisteredAction(_ event: UIControl.Event, on field: PPTextField) throws {
        // Package XCTest 没有 App 宿主。检查 UIKit 注册的事件路由，直接调用对应 target；
        // 不依赖 UIApplication 分发人工触发的编辑事件，也不模拟系统键盘。
        let actions = try XCTUnwrap(field.actions(forTarget: field, forControlEvent: event))
        XCTAssertEqual(actions.count, 1)
        let selector = NSSelectorFromString(try XCTUnwrap(actions.first))
        XCTAssertTrue(field.responds(to: selector))
        guard field.responds(to: selector) else { return }
        _ = field.perform(selector)
    }
}

private final class SampleDelegate: NSObject, UITextFieldDelegate {}
// Report an active composition without depending on an installed keyboard or app host.
private final class ComposingTextField: PPTextField {
    var isComposing = false

    override var markedTextRange: UITextRange? {
        guard isComposing else { return super.markedTextRange }
        return textRange(from: beginningOfDocument, to: endOfDocument)
    }

    override func unmarkText() {
        isComposing = false
        super.unmarkText()
    }
}
#endif
