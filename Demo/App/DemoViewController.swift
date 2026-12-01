import UIKit
import PPTextField

final class DemoViewController: UIViewController {
    private let examples = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let scroll = UIScrollView()
        scroll.accessibilityIdentifier = "examples"
        scroll.keyboardDismissMode = .interactive
        examples.axis = .vertical
        examples.spacing = 24
        examples.directionalLayoutMargins = .init(top: 20, leading: 20, bottom: 24, trailing: 20)
        examples.isLayoutMarginsRelativeArrangement = true
        view.addSubview(scroll)
        scroll.addSubview(examples)
        scroll.translatesAutoresizingMaskIntoConstraints = false
        examples.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            examples.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            examples.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            examples.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            examples.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            examples.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor)
        ])

        examples.addArrangedSubview(label("PPTextFieldDemo", style: .largeTitle))
        addPrice()
        addExample("Nickname", id: "nickname", hint: "Up to 8 characters. Letters, numbers and underscore.",
                   rules: .init(maximumLength: 8, allowsSpecialCharacters: false, additionalAllowedCharacters: ["_"]))
        addExample("Verification code", id: "code", hint: "Up to 6 ASCII digits.",
                   rules: .init(mode: .digits, maximumLength: 6), keyboard: .numberPad)
        addExample("Mobile number", id: "phone", hint: "Up to 11 ASCII digits. Check the number separately.",
                   rules: .init(mode: .phone), keyboard: .phonePad)
        addExample("Password", id: "password", hint: "Up to 16 characters. ASCII letters, digits, ! and _.",
                   rules: .init(mode: .password, maximumLength: 16, additionalAllowedCharacters: ["!", "_"]),
                   secure: true)
    }

    private func addPrice() {
        let (section, price) = addExample(
            "Amount", id: "price", hint: "Up to two fractional digits. Select all to replace the amount.",
            rules: .init(mode: .decimal(), maximumLength: 12), keyboard: .decimalPad
        )
        section.addArrangedSubview(button("Select all") { [weak price] in
            guard let price else { return }
            price.becomeFirstResponder()
            price.selectAll(nil)
        })

        let feedback = label("", style: .footnote)
        section.addArrangedSubview(feedback)
        for (title, value) in [("Paste valid sample", "34.56"), ("Paste invalid sample", "12.345")] {
            section.addArrangedSubview(button(title) { [weak price, weak feedback] in
                guard let price else { return }
                price.becomeFirstResponder()
                price.selectAll(nil)
                price.paste(itemProviders: [NSItemProvider(object: value as NSString)])
                feedback?.text = "Paste attempted: " + value
            })
        }
        let assign = button("Set validated amount") { [weak price, weak feedback] in
            let accepted = price?.setValidatedText("99.95", notify: true) == true
            feedback?.text = accepted ? "Amount set to 99.95" : "Assignment rejected"
        }
        section.addArrangedSubview(assign)
    }

    @discardableResult
    private func addExample(
        _ title: String, id: String, hint: String, rules: PPTextFieldRules,
        keyboard: UIKeyboardType = .default, secure: Bool = false
    ) -> (UIStackView, PPTextField) {
        let field = PPTextField(frame: .zero)
        field.rules = rules
        field.keyboardType = keyboard
        field.borderStyle = .roundedRect
        field.placeholder = title
        field.accessibilityLabel = title
        field.accessibilityIdentifier = id
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.spellCheckingType = .no
        field.isSecureTextEntry = secure
        field.font = .preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true

        let feedback = label("Accepted: empty", style: .footnote)
        feedback.accessibilityIdentifier = id == "price" ? "accepted" : id + "-feedback"
        let editing = label("", style: .footnote)
        editing.accessibilityIdentifier = id + "-editing"
        field.onTextChanged = { [weak feedback] field in
            let value = field.text ?? ""
            if value.isEmpty {
                feedback?.text = "Accepted: empty"
            } else {
                feedback?.text = "Accepted: " + (secure ? "\(value.count) characters" : value)
            }
        }
        field.onReturn = { [weak feedback] field in
            feedback?.text = secure ? "Return pressed" : "Return: " + (field.text ?? "")
            field.resignFirstResponder()
        }
        field.onEditingEnded = { [weak editing] _ in editing?.text = "Editing ended" }

        let toolbar = UIToolbar()
        toolbar.items = [
            UIBarButtonItem(systemItem: .flexibleSpace),
            UIBarButtonItem(title: "Done editing", primaryAction: UIAction { [weak field] _ in
                field?.resignFirstResponder()
            })
        ]
        toolbar.sizeToFit()
        field.inputAccessoryView = toolbar

        let section = UIStackView(arrangedSubviews: [label(title, style: .headline),
                                                     label(hint, style: .subheadline), field, feedback, editing])
        section.axis = .vertical
        section.spacing = 6
        examples.addArrangedSubview(section)
        return (section, field)
    }

    private func label(_ text: String, style: UIFont.TextStyle) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        return label
    }

    private func button(_ title: String, action: @escaping () -> Void) -> UIButton {
        UIButton(type: .system, primaryAction: UIAction(title: title) { _ in action() })
    }
}
