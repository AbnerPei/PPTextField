import UIKit
import PPTextField

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = PriceController()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

final class PriceController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let price = PPTextField(frame: .zero)
        price.rules = .init(mode: .decimal())
        price.borderStyle = .roundedRect
        price.placeholder = "Price"
        price.accessibilityIdentifier = "price"
        price.autocorrectionType = .no
        price.spellCheckingType = .no

        let accepted = UILabel()
        accepted.accessibilityIdentifier = "accepted"
        accepted.text = "Accepted: empty"
        price.onTextChanged = { [weak accepted] field in
            accepted?.text = "Accepted: " + (field.text ?? "")
        }

        let stack = UIStackView(arrangedSubviews: [price, accepted])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor)
        ])
    }
}
