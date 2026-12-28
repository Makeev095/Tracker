import UIKit

protocol NewTrackerViewControllerDelegate: AnyObject {
    func didCreateTracker(_ tracker: Tracker, categoryTitle: String)
    func didUpdateTracker(_ tracker: Tracker, categoryTitle: String)
}

final class NewTrackerViewController: UIViewController {

    private enum Option: Int, CaseIterable {
        case category
        case schedule
    }

    weak var delegate: NewTrackerViewControllerDelegate?

    private let isHabit: Bool
    private let editingTracker: Tracker?
    private var selectedSchedule: Set<WeekDay> = []
    private var selectedCategoryTitle: String?
    private let nameLimit = 38
    private var selectedEmoji: String?
    private var selectedColor: UIColor?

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
        textField.placeholder = "Введите название трекера"
        textField.backgroundColor = UIColor(named: "ypBackground")
        textField.layer.cornerRadius = 16
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        textField.leftViewMode = .always
        textField.rightViewMode = .always
        textField.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        textField.clearButtonMode = .never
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

    private let optionsTableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = UIColor(named: "ypBackground")
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.separatorColor = UIColor(named: "ypGray")
        tableView.isScrollEnabled = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "OptionCell")
        return tableView
    }()

    private var optionsTableHeightConstraint: NSLayoutConstraint?
    private var buttonsBottomConstraint: NSLayoutConstraint?
    private var limitLabelHeightConstraint: NSLayoutConstraint?

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .onDrag
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()

    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let emojiTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Emoji"
        label.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        label.textColor = UIColor(named: "ypBlack")
        return label
    }()

    private let emojiCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 5
        layout.minimumLineSpacing = 0
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.register(EmojiCell.self, forCellWithReuseIdentifier: EmojiCell.reuseIdentifier)
        return collectionView
    }()

    private let colorTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Цвет"
        label.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        label.textColor = UIColor(named: "ypBlack")
        return label
    }()

    private let colorCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 5
        layout.minimumLineSpacing = 0
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.register(ColorCell.self, forCellWithReuseIdentifier: ColorCell.reuseIdentifier)
        return collectionView
    }()

    private let buttonsStack: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        return stack
    }()

    private let cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Отменить", for: .normal)
        button.setTitleColor(UIColor(named: "ypRed"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(named: "ypRed")?.cgColor
        return button
    }()

    private let createButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Создать", for: .normal)
        button.setTitleColor(UIColor(named: "ypWhite"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 16
        return button
    }()

    init(isHabit: Bool, tracker: Tracker? = nil, categoryTitle: String? = nil) {
        self.isHabit = isHabit
        self.editingTracker = tracker
        self.selectedSchedule = tracker?.schedule ?? []
        self.selectedCategoryTitle = categoryTitle
        self.selectedEmoji = tracker?.emoji
        self.selectedColor = tracker?.color
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "ypWhite") ?? .systemBackground
        if editingTracker != nil {
            navigationItem.title = isHabit ? "Редактирование привычки" : "Редактирование события"
            createButton.setTitle("Сохранить", for: .normal)
        } else {
            navigationItem.title = isHabit ? "Новая привычка" : "Новое нерегулярное событие"
        }
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.hidesBackButton = true

        optionsTableView.dataSource = self
        optionsTableView.delegate = self
        emojiCollectionView.dataSource = self
        emojiCollectionView.delegate = self
        colorCollectionView.dataSource = self
        colorCollectionView.delegate = self
        nameTextField.delegate = self
        nameTextField.addTarget(self, action: #selector(didChangeName), for: .editingChanged)
        cancelButton.addTarget(self, action: #selector(didTapCancel), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(didTapCreate), for: .touchUpInside)

        setupLayout()
        if let editingTracker {
            nameTextField.text = editingTracker.name
        }
        updateClearButton()
        updateCreateButtonState()
        registerKeyboardNotifications()

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupLayout() {
        buttonsStack.addArrangedSubview(cancelButton)
        buttonsStack.addArrangedSubview(createButton)

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(nameTextField)
        contentView.addSubview(limitLabel)
        contentView.addSubview(optionsTableView)
        contentView.addSubview(emojiTitleLabel)
        contentView.addSubview(emojiCollectionView)
        contentView.addSubview(colorTitleLabel)
        contentView.addSubview(colorCollectionView)
        view.addSubview(buttonsStack)

        let tableHeight = CGFloat(optionsCount) * 75
        let heightConstraint = optionsTableView.heightAnchor.constraint(equalToConstant: tableHeight)
        optionsTableHeightConstraint = heightConstraint

        let bottomConstraint = buttonsStack.bottomAnchor.constraint(
            equalTo: view.safeAreaLayoutGuide.bottomAnchor,
            constant: -16
        )
        buttonsBottomConstraint = bottomConstraint

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: buttonsStack.topAnchor, constant: -16),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            nameTextField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 75),

            limitLabel.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 8),
            limitLabel.leadingAnchor.constraint(equalTo: nameTextField.leadingAnchor),
            limitLabel.trailingAnchor.constraint(equalTo: nameTextField.trailingAnchor),
            {
                let height = limitLabel.heightAnchor.constraint(equalToConstant: 0)
                limitLabelHeightConstraint = height
                return height
            }(),

            optionsTableView.topAnchor.constraint(equalTo: limitLabel.bottomAnchor, constant: 24),
            optionsTableView.leadingAnchor.constraint(equalTo: nameTextField.leadingAnchor),
            optionsTableView.trailingAnchor.constraint(equalTo: nameTextField.trailingAnchor),
            heightConstraint,

            emojiTitleLabel.topAnchor.constraint(equalTo: optionsTableView.bottomAnchor, constant: 32),
            emojiTitleLabel.leadingAnchor.constraint(equalTo: nameTextField.leadingAnchor, constant: 12),
            emojiTitleLabel.trailingAnchor.constraint(equalTo: nameTextField.trailingAnchor),

            emojiCollectionView.topAnchor.constraint(equalTo: emojiTitleLabel.bottomAnchor, constant: 24),
            emojiCollectionView.leadingAnchor.constraint(equalTo: nameTextField.leadingAnchor),
            emojiCollectionView.trailingAnchor.constraint(equalTo: nameTextField.trailingAnchor),
            emojiCollectionView.heightAnchor.constraint(equalToConstant: 156),

            colorTitleLabel.topAnchor.constraint(equalTo: emojiCollectionView.bottomAnchor, constant: 16),
            colorTitleLabel.leadingAnchor.constraint(equalTo: emojiTitleLabel.leadingAnchor),
            colorTitleLabel.trailingAnchor.constraint(equalTo: nameTextField.trailingAnchor),

            colorCollectionView.topAnchor.constraint(equalTo: colorTitleLabel.bottomAnchor, constant: 24),
            colorCollectionView.leadingAnchor.constraint(equalTo: nameTextField.leadingAnchor),
            colorCollectionView.trailingAnchor.constraint(equalTo: nameTextField.trailingAnchor),
            colorCollectionView.heightAnchor.constraint(equalToConstant: 156),
            colorCollectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),

            buttonsStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonsStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            bottomConstraint,
            buttonsStack.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    private func registerKeyboardNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        let keyboardInView = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardInView.minY)
        buttonsBottomConstraint?.constant = overlap > 0 ? -(overlap - view.safeAreaInsets.bottom + 8) : -16
        UIView.animate(withDuration: duration) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        buttonsBottomConstraint?.constant = -16
        UIView.animate(withDuration: duration) {
            self.view.layoutIfNeeded()
        }
    }

    private var optionsCount: Int {
        isHabit ? Option.allCases.count : 1
    }

    private var isNameValid: Bool {
        let name = (nameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return !name.isEmpty && name.count <= nameLimit
    }

    @objc private func didChangeName() {
        updateLimitWarning(nameTextField.text?.count ?? 0)
        updateClearButton()
        updateCreateButtonState()
    }

    @objc private func didTapClearName() {
        nameTextField.text = ""
        didChangeName()
    }

    private func updateLimitWarning(_ count: Int) {
        let isExceeded = count >= nameLimit
        limitLabel.isHidden = !isExceeded
        limitLabelHeightConstraint?.constant = isExceeded ? 22 : 0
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

    @objc private func hideKeyboard() {
        view.endEditing(true)
    }

    @objc private func didTapCancel() {
        presentingViewController?.dismiss(animated: true)
    }

    @objc private func didTapCreate() {
        let name = (nameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard isNameValid, let selectedEmoji, let selectedColor, let selectedCategoryTitle else { return }
        if isHabit && selectedSchedule.isEmpty { return }

        let tracker = Tracker(
            id: editingTracker?.id ?? UUID(),
            name: name,
            color: selectedColor,
            emoji: selectedEmoji,
            schedule: isHabit ? selectedSchedule : []
        )
        if editingTracker == nil {
            delegate?.didCreateTracker(tracker, categoryTitle: selectedCategoryTitle)
        } else {
            delegate?.didUpdateTracker(tracker, categoryTitle: selectedCategoryTitle)
        }
        presentingViewController?.dismiss(animated: true)
    }

    private func updateCreateButtonState() {
        let isEnabled = isNameValid
            && selectedEmoji != nil
            && selectedColor != nil
            && selectedCategoryTitle != nil
            && (!isHabit || !selectedSchedule.isEmpty)
        createButton.isEnabled = isEnabled
        createButton.backgroundColor = isEnabled
            ? UIColor(named: "ypBlack")
            : UIColor(named: "ypGray")
    }

    private func scheduleSubtitle() -> String? {
        guard !selectedSchedule.isEmpty else { return nil }
        if selectedSchedule.count == WeekDay.allCases.count {
            return "Каждый день"
        }
        return WeekDay.allCases
            .filter { selectedSchedule.contains($0) }
            .map(\.shortTitle)
            .joined(separator: ", ")
    }
}

extension NewTrackerViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        optionsCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OptionCell", for: indexPath)
        var content = UIListContentConfiguration.subtitleCell()
        content.textProperties.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        content.textProperties.color = UIColor(named: "ypBlack") ?? .label
        content.secondaryTextProperties.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        content.secondaryTextProperties.color = UIColor(named: "ypGray") ?? .secondaryLabel

        if indexPath.row == Option.category.rawValue {
            content.text = "Категория"
            content.secondaryText = selectedCategoryTitle
        } else {
            content.text = "Расписание"
            content.secondaryText = scheduleSubtitle()
        }

        cell.contentConfiguration = content
        cell.backgroundColor = UIColor(named: "ypBackground")
        cell.accessoryType = .disclosureIndicator
        cell.selectionStyle = .none
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == Option.category.rawValue {
            let categoriesViewController = CategoriesViewController(selectedTitle: selectedCategoryTitle)
            categoriesViewController.delegate = self
            navigationController?.pushViewController(categoriesViewController, animated: true)
            return
        }

        guard isHabit, indexPath.row == Option.schedule.rawValue else { return }

        let scheduleViewController = ScheduleViewController(selectedDays: selectedSchedule)
        scheduleViewController.delegate = self
        navigationController?.pushViewController(scheduleViewController, animated: true)
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let isFirst = indexPath.row == 0
        let isLast = indexPath.row == optionsCount - 1
        cell.separatorInset = isLast
            ? UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
            : UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        var corners: CACornerMask = []
        if isFirst {
            corners.insert(.layerMinXMinYCorner)
            corners.insert(.layerMaxXMinYCorner)
        }
        if isLast {
            corners.insert(.layerMinXMaxYCorner)
            corners.insert(.layerMaxXMaxYCorner)
        }
        cell.layer.cornerRadius = corners.isEmpty ? 0 : 16
        cell.layer.maskedCorners = corners
        cell.layer.masksToBounds = true
    }
}

extension NewTrackerViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView === emojiCollectionView ? TrackerPalette.emojis.count : TrackerPalette.colors.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        if collectionView === emojiCollectionView {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: EmojiCell.reuseIdentifier,
                for: indexPath
            ) as? EmojiCell else {
                return UICollectionViewCell()
            }
            let emoji = TrackerPalette.emojis[indexPath.item]
            cell.configure(emoji: emoji, isSelected: emoji == selectedEmoji)
            return cell
        }

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ColorCell.reuseIdentifier,
            for: indexPath
        ) as? ColorCell else {
            return UICollectionViewCell()
        }
        let color = TrackerPalette.colors[indexPath.item]
        cell.configure(color: color, isSelected: color.hexString == selectedColor?.hexString)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView === emojiCollectionView {
            selectedEmoji = TrackerPalette.emojis[indexPath.item]
            emojiCollectionView.reloadData()
        } else {
            selectedColor = TrackerPalette.colors[indexPath.item]
            colorCollectionView.reloadData()
        }
        updateCreateButtonState()
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: 52, height: 52)
    }
}

extension NewTrackerViewController: UITextFieldDelegate {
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
            updateLimitWarning(updated.count)
            return false
        }
        return true
    }
}

extension NewTrackerViewController: ScheduleViewControllerDelegate {
    func didConfirmSchedule(_ schedule: Set<WeekDay>) {
        selectedSchedule = schedule
        optionsTableView.reloadData()
        updateCreateButtonState()
    }
}

extension NewTrackerViewController: CategoriesViewControllerDelegate {
    func didSelectCategory(_ title: String) {
        selectedCategoryTitle = title
        optionsTableView.reloadData()
        updateCreateButtonState()
    }
}
