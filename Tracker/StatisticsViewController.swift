import UIKit

final class StatisticsViewController: UIViewController {

    private let recordStore = TrackerRecordStore()

    private let emptyImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "EmptyStatistics"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = L10n.emptyStatistics
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(named: "ypBlack")
        label.textAlignment = .center
        return label
    }()

    private let cardView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(named: "ypWhite")
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        return view
    }()

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        label.textColor = UIColor(named: "ypBlack")
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(named: "ypBlack")
        label.text = L10n.statisticsCompleted
        return label
    }()

    private let gradientLayer = CAGradientLayer()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "ypWhite") ?? .systemBackground
        navigationItem.title = L10n.statisticsTitle
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        setupLayout()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadStatistics()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        applyGradientBorder()
    }

    private func setupLayout() {
        view.addSubview(emptyImageView)
        view.addSubview(emptyLabel)
        view.addSubview(cardView)
        cardView.addSubview(valueLabel)
        cardView.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            emptyImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),

            emptyLabel.topAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 8),
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            cardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            cardView.heightAnchor.constraint(equalToConstant: 90),

            valueLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            valueLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            valueLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),

            subtitleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 7),
            subtitleLabel.leadingAnchor.constraint(equalTo: valueLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: valueLabel.trailingAnchor)
        ])
    }

    private func reloadStatistics() {
        let count = recordStore.fetchRecords().count
        valueLabel.text = "\(count)"
        let isEmpty = count == 0
        emptyImageView.isHidden = !isEmpty
        emptyLabel.isHidden = !isEmpty
        cardView.isHidden = isEmpty
    }

    private func applyGradientBorder() {
        gradientLayer.removeFromSuperlayer()
        guard !cardView.isHidden else { return }

        gradientLayer.frame = cardView.bounds
        gradientLayer.colors = [
            UIColor(red: 253 / 255, green: 76 / 255, blue: 73 / 255, alpha: 1).cgColor,
            UIColor(red: 70 / 255, green: 230 / 255, blue: 157 / 255, alpha: 1).cgColor,
            UIColor(red: 0 / 255, green: 123 / 255, blue: 250 / 255, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)

        let mask = CAShapeLayer()
        mask.path = UIBezierPath(roundedRect: cardView.bounds.insetBy(dx: 1.5, dy: 1.5), cornerRadius: 16).cgPath
        mask.fillColor = UIColor.clear.cgColor
        mask.strokeColor = UIColor.white.cgColor
        mask.lineWidth = 3
        gradientLayer.mask = mask
        cardView.layer.addSublayer(gradientLayer)
    }
}
