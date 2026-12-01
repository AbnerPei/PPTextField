import UIKit
import PPTextField

final class PriceViewController: UIViewController {
    private let priceField = PPTextField(frame: .zero)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        priceField.rules = .init(mode: .decimal(fractionDigits: 2), maximumLength: 12)
        priceField.keyboardType = .decimalPad
        priceField.placeholder = "请输入价格"
        priceField.borderStyle = .roundedRect
        priceField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(priceField)
        NSLayoutConstraint.activate([
            priceField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            priceField.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            priceField.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
        ])
    }
}
