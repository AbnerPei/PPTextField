#if canImport(UIKit)
import UIKit

/// UIKit 输入框。保留调用方的 delegate，不要求替换或转发代理。
@MainActor
open class PPTextField: UITextField {
    public var rules = PPTextFieldRules() {
        didSet {
            guard markedTextRange == nil else { return }
            if !rules.accepts(acceptedText) { acceptedText = "" }
            settleCurrentText(restoreSelection: true)
        }
    }

    public var onTextChanged: ((PPTextField) -> Void)?
    public var onEditingEnded: ((PPTextField) -> Void)?
    public var onReturn: ((PPTextField) -> Void)?

    private var acceptedText = ""
    private var isUpdatingText = false

    public override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    private func configure() {
        clearButtonMode = .whileEditing
        addTarget(self, action: #selector(editingBegan), for: .editingDidBegin)
        addTarget(self, action: #selector(editingChanged), for: .editingChanged)
        addTarget(self, action: #selector(editingEnded), for: .editingDidEnd)
        addTarget(self, action: #selector(returnTapped), for: .editingDidEndOnExit)
        if let text, rules.accepts(text) { acceptedText = text }
    }

    /// 代码赋值时也验证输入。不发 UIKit 的 editingChanged，避免和用户输入混淆。
    @discardableResult
    public func setValidatedText(_ value: String, notify: Bool = false) -> Bool {
        guard markedTextRange == nil, rules.accepts(value) else { return false }
        let changed = text != value
        acceptedText = value
        text = value
        if changed, notify { onTextChanged?(self) }
        return true
    }

    open override func unmarkText() {
        super.unmarkText()
        // 某些输入法提交候选词时，最后一次 editingChanged 发生在 unmark 之前。
        settleCurrentText(restoreSelection: true)
    }

    @objc private func editingBegan() {
        if markedTextRange == nil, let text, rules.accepts(text) {
            acceptedText = text
        }
    }

    @objc private func editingChanged() {
        settleCurrentText(restoreSelection: true)
    }

    @objc private func editingEnded() {
        settleCurrentText(restoreSelection: false)
        onEditingEnded?(self)
    }

    @objc private func returnTapped() {
        settleCurrentText(restoreSelection: false)
        onReturn?(self)
    }

    private func settleCurrentText(restoreSelection: Bool) {
        // 中文拼音、日文转换等组合输入尚未提交，不能提前截断。
        guard !isUpdatingText, markedTextRange == nil else { return }
        let candidate = text ?? ""
        guard rules.accepts(candidate) else {
            let offset = zip(candidate, acceptedText)
                .prefix(while: { $0.0 == $0.1 })
                .reduce(0) { $0 + String($1.1).utf16.count }
            isUpdatingText = true
            defer { isUpdatingText = false }
            text = acceptedText
            if restoreSelection,
               let position = position(from: beginningOfDocument, offset: offset) {
                selectedTextRange = textRange(from: position, to: position)
            }
            return
        }
        guard candidate != acceptedText else { return }
        acceptedText = candidate
        onTextChanged?(self)
    }
}
#endif
