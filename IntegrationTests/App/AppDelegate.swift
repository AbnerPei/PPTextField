import UIKit
import PPTextField

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        configurationForConnecting session: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = PriceController()
        self.window = window
        window.makeKeyAndVisible()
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

        let selectAll = UIButton(type: .system, primaryAction: UIAction(title: "Select all") { _ in
            price.selectAll(nil)
        })
        let paste = UIButton(type: .system, primaryAction: UIAction(title: "Paste fixture") { _ in
            let value = price.text == "7" ? "34.56" : "12.345"
            price.selectAll(nil)
            price.paste(itemProviders: [NSItemProvider(object: value as NSString)])
        })

        let stack = UIStackView(arrangedSubviews: [price, accepted, selectAll, paste])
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
