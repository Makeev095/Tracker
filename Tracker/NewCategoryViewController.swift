import UIKit

final class NewCategoryViewController: UIViewController {

    var onCategoryCreated: (() -> Void)?

    private let store = TrackerCategoryStore()
    private let nameLimit = 38

    private lazy var clearNameButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        button.tintColor = UIColor(named: "ypGray")
        button.addTarget(self, action: #selector(didTapClearName), for: .touchUpInside)
        button.frame = CGRect(x: 0, y: 0, width: 28, height: 28)
        return button
    }()

    private let nameTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Введите название категории"
        textField.backgroundColor = UIColor(named: "ypBackground")
        textField.layer.cornerRadius = 16
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        textField.leftViewMode = .always
        textField.rightViewMode = .always
        textField.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        textField.returnKeyType = .done
        return textField
    }()

    private let limitLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Ограничение 38 символов"
        label.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        label.textColor = UIColor(named: "ypRed")
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()

    private let doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Готово", for: .normal)
        button.setTitleColor(UIColor(named: "ypWhite"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = UIColor(named: "ypGray")
        button.layer.cornerRadius = 16
        button.isEnabled = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "ypWhite") ?? .systemBackground
        navigationItem.title = "Новая категория"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.hidesBackButton = true

        nameTextField.delegate = self
        nameTextField.addTarget(self, action: #selector(didChangeName), for: .editingChanged)
        doneButton.addTarget(self, action: #selector(didTapDone), for: .touchUpInside)
        updateClearButton()

        view.addSubview(nameTextField)
        view.addSubview(limitLabel)
        view.addSubview(doneButton)

        NSLayoutConstraint.activate([
            nameTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            nameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 75),

            limitLabel.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 8),
            limitLabel.leadingAnchor.constraint(equalTo: nameTextField.leadingAnchor),
            limitLabel.trailingAnchor.constraint(equalTo: nameTextField.trailingAnchor),

            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    @objc private func didChangeName() {
        let text = nameTextField.text ?? ""
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        limitLabel.isHidden = text.count < nameLimit
        let isEnabled = !trimmed.isEmpty && text.count <= nameLimit
        doneButton.isEnabled = isEnabled
        doneButton.backgroundColor = isEnabled ? UIColor(named: "ypBlack") : UIColor(named: "ypGray")
        updateClearButton()
    }

    @objc private func didTapClearName() {
        nameTextField.text = ""
        didChangeName()
    }

    @objc private func hideKeyboard() {
        view.endEditing(true)
    }

    @objc private func didTapDone() {
        let title = (nameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        store.addCategory(title: title)
        onCategoryCreated?()
        navigationController?.popViewController(animated: true)
    }

    private func updateClearButton() {
        let hasText = !(nameTextField.text ?? "").isEmpty
        let width: CGFloat = hasText ? 44 : 16
        let container = UIView(frame: CGRect(x: 0, y: 0, width: width, height: 75))
        if hasText {
            clearNameButton.center = CGPoint(x: 14, y: 37.5)
            container.addSubview(clearNameButton)
        }
        nameTextField.rightView = container
    }
}

extension NewCategoryViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        let current = textField.text ?? ""
        guard let stringRange = Range(range, in: current) else { return false }
        let updated = current.replacingCharacters(in: stringRange, with: string)
        if updated.count > nameLimit {
            limitLabel.isHidden = false
            return false
        }
        return true
    }
}
