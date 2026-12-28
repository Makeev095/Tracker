import UIKit

protocol CategoriesViewControllerDelegate: AnyObject {
    func didSelectCategory(_ title: String)
}

final class CategoriesViewController: UIViewController {

    weak var delegate: CategoriesViewControllerDelegate?

    private let viewModel: CategoriesViewModel

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = UIColor(named: "ypBackground")
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.separatorColor = UIColor(named: "ypGray")
        tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)
        return tableView
    }()

    private let emptyImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "EmptyTrackers"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Привычки и события можно\nобъединить по смыслу"
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(named: "ypBlack")
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()

    private let addButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Добавить категорию", for: .normal)
        button.setTitleColor(UIColor(named: "ypWhite"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = UIColor(named: "ypBlack")
        button.layer.cornerRadius = 16
        return button
    }()

    private var tableHeightConstraint: NSLayoutConstraint?

    init(selectedTitle: String?) {
        viewModel = CategoriesViewModel(selectedTitle: selectedTitle)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "ypWhite") ?? .systemBackground
        navigationItem.title = "Категория"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.hidesBackButton = true

        tableView.dataSource = self
        tableView.delegate = self
        addButton.addTarget(self, action: #selector(didTapAddCategory), for: .touchUpInside)

        bindViewModel()
        setupLayout()
        updateEmptyState()
    }

    private func bindViewModel() {
        viewModel.onCategoriesChanged = { [weak self] in
            self?.tableView.reloadData()
            self?.updateTableHeight()
            self?.updateEmptyState()
        }
        viewModel.onCategorySelected = { [weak self] title in
            self?.delegate?.didSelectCategory(title)
            self?.navigationController?.popViewController(animated: true)
        }
    }

    private func setupLayout() {
        view.addSubview(tableView)
        view.addSubview(emptyImageView)
        view.addSubview(emptyLabel)
        view.addSubview(addButton)

        let heightConstraint = tableView.heightAnchor.constraint(equalToConstant: 0)
        tableHeightConstraint = heightConstraint

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            heightConstraint,

            emptyImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),

            emptyLabel.topAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 8),
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            emptyLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),

            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            addButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateTableHeight()
    }

    private func updateTableHeight() {
        let maxHeight = addButton.frame.minY - tableView.frame.minY - 16
        let contentHeight = CGFloat(viewModel.numberOfCategories) * 75
        tableHeightConstraint?.constant = min(contentHeight, max(maxHeight, 0))
        tableView.isScrollEnabled = contentHeight > maxHeight
    }

    private func updateEmptyState() {
        let isEmpty = viewModel.isEmpty
        emptyImageView.isHidden = !isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }

    @objc private func didTapAddCategory() {
        let newCategoryViewController = NewCategoryViewController()
        newCategoryViewController.onCategoryCreated = { [weak self] in
            self?.viewModel.loadCategories()
        }
        navigationController?.pushViewController(newCategoryViewController, animated: true)
    }
}

extension CategoriesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfCategories
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryCell.reuseIdentifier,
            for: indexPath
        ) as? CategoryCell else {
            return UITableViewCell()
        }
        cell.configure(
            title: viewModel.title(at: indexPath.row),
            isSelected: viewModel.isSelected(at: indexPath.row)
        )
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.selectCategory(at: indexPath.row)
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let isFirst = indexPath.row == 0
        let isLast = indexPath.row == viewModel.numberOfCategories - 1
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
