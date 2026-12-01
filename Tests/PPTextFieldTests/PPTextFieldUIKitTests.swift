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
#endif
