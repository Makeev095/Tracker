import UIKit

final class TrackersViewController: UIViewController {

    private let trackerStore = TrackerStore()
    private let categoryStore = TrackerCategoryStore()
    private let recordStore = TrackerRecordStore()

    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []
    private var completedTrackerIDs: Set<UUID> = []
    private var visibleCategories: [TrackerCategory] = []
    private var currentDate = Date()
    private var currentFilter: TrackerFilter = .all

    private lazy var datePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.preferredDatePickerStyle = .compact
        datePicker.datePickerMode = .date
        datePicker.locale = Locale.current
        datePicker.date = Date()
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        return datePicker
    }()

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 80, right: 0)
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: TrackerCell.reuseIdentifier)
        collectionView.register(
            TrackerCategoryHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerCategoryHeader.reuseIdentifier
        )
        return collectionView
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
        label.text = L10n.emptyTrackers
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(named: "ypBlack")
        label.textAlignment = .center
        return label
    }()

    private let filtersButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(L10n.filtersButton, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        button.backgroundColor = UIColor(named: "ypBlue")
        button.layer.cornerRadius = 16
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "ypWhite") ?? .systemBackground
        setupNavigationBar()
        setupCollectionView()
        setupEmptyState()
        setupFiltersButton()
        trackerStore.delegate = self
        reloadFromStore()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsService.report(event: .open)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        AnalyticsService.report(event: .close)
    }

    private func setupNavigationBar() {
        navigationItem.title = L10n.trackersTitle
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(didTapAddButton)
        )
        addButton.tintColor = UIColor(named: "ypBlack")
        navigationItem.leftBarButtonItem = addButton
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupEmptyState() {
        view.addSubview(emptyImageView)
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            emptyImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),

            emptyLabel.topAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 8),
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            emptyLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func setupFiltersButton() {
        filtersButton.addTarget(self, action: #selector(didTapFilters), for: .touchUpInside)
        view.addSubview(filtersButton)
        NSLayoutConstraint.activate([
            filtersButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filtersButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            filtersButton.widthAnchor.constraint(equalToConstant: 114),
            filtersButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    @objc private func didTapAddButton() {
        AnalyticsService.report(event: .click, item: .addTrack)
        let typeViewController = TrackerTypeViewController()
        typeViewController.onSelectHabit = { [weak self] in
            self?.showNewTracker(isHabit: true)
        }
        typeViewController.onSelectIrregularEvent = { [weak self] in
            self?.showNewTracker(isHabit: false)
        }

        let navigationController = UINavigationController(rootViewController: typeViewController)
        present(navigationController, animated: true)
    }

    @objc private func didTapFilters() {
        AnalyticsService.report(event: .click, item: .filter)
        let filtersViewController = FiltersViewController(selectedFilter: currentFilter)
        filtersViewController.delegate = self
        let navigationController = UINavigationController(rootViewController: filtersViewController)
        present(navigationController, animated: true)
    }

    private func showNewTracker(isHabit: Bool, tracker: Tracker? = nil, categoryTitle: String? = nil) {
        let newTrackerViewController = NewTrackerViewController(
            isHabit: isHabit,
            tracker: tracker,
            categoryTitle: categoryTitle
        )
        newTrackerViewController.delegate = self
        if tracker == nil {
            let navigation = (presentedViewController as? UINavigationController)
                ?? (navigationController?.presentedViewController as? UINavigationController)
            navigation?.pushViewController(newTrackerViewController, animated: true)
        } else {
            let navigationController = UINavigationController(rootViewController: newTrackerViewController)
            present(navigationController, animated: true)
        }
    }

    @objc private func dateChanged(_ sender: UIDatePicker) {
        currentDate = sender.date
        reloadVisibleCategories()
    }

    func setCurrentDate(_ date: Date) {
        currentDate = date
        datePicker.date = date
        reloadVisibleCategories()
    }

    private func trackersForCurrentDate() -> [TrackerCategory] {
        let weekday = WeekDay.from(date: currentDate)
        return categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                tracker.schedule.isEmpty || tracker.schedule.contains(weekday)
            }
            guard !trackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: trackers)
        }
    }

    private func reloadVisibleCategories() {
        reloadCompletedIDs()
        let dayCategories = trackersForCurrentDate()
        visibleCategories = dayCategories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                switch currentFilter {
                case .all, .today:
                    return true
                case .completed:
                    return completedTrackerIDs.contains(tracker.id)
                case .uncompleted:
                    return !completedTrackerIDs.contains(tracker.id)
                }
            }
            guard !trackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: trackers)
        }

        let hasTrackersForDay = !dayCategories.isEmpty
        let isFilteredEmpty = hasTrackersForDay && visibleCategories.isEmpty
        let isCompletelyEmpty = !hasTrackersForDay

        emptyImageView.image = UIImage(named: isFilteredEmpty ? "EmptySearch" : "EmptyTrackers")
        emptyLabel.text = isFilteredEmpty ? L10n.emptySearch : L10n.emptyTrackers
        emptyImageView.isHidden = !(isCompletelyEmpty || isFilteredEmpty)
        emptyLabel.isHidden = emptyImageView.isHidden
        collectionView.isHidden = visibleCategories.isEmpty
        filtersButton.isHidden = !hasTrackersForDay
        filtersButton.setTitleColor(currentFilter.isRestrictive ? UIColor(named: "ypRed") : .white, for: .normal)
        collectionView.reloadData()
    }

    private func reloadCompletedIDs() {
        completedTrackerIDs = Set(
            completedTrackers
                .filter { Calendar.current.isDate($0.date, inSameDayAs: currentDate) }
                .map(\.trackerId)
        )
    }

    private func reloadFromStore() {
        categories = categoryStore.fetchCategories()
        completedTrackers = recordStore.fetchRecords()
        reloadCompletedIDs()
        reloadVisibleCategories()
    }

    private func completedDays(for trackerId: UUID) -> Int {
        completedTrackers.filter { $0.trackerId == trackerId }.count
    }

    private func isFutureDate(_ date: Date) -> Bool {
        Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: Date())
    }

    private func tracker(at indexPath: IndexPath) -> Tracker {
        visibleCategories[indexPath.section].trackers[indexPath.item]
    }

    private func confirmDelete(_ tracker: Tracker) {
        let alert = UIAlertController(title: nil, message: L10n.deleteConfirm, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: L10n.delete, style: .destructive) { [weak self] _ in
            self?.trackerStore.deleteTracker(id: tracker.id)
        })
        alert.addAction(UIAlertAction(title: L10n.cancel, style: .cancel))
        present(alert, animated: true)
    }
}

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.reuseIdentifier,
            for: indexPath
        ) as? TrackerCell else {
            return UICollectionViewCell()
        }

        let tracker = tracker(at: indexPath)
        cell.configure(
            tracker: tracker,
            completedDays: completedDays(for: tracker.id),
            isCompleted: completedTrackerIDs.contains(tracker.id)
        )
        cell.delegate = self
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: TrackerCategoryHeader.reuseIdentifier,
                for: indexPath
              ) as? TrackerCategoryHeader else {
            return UICollectionReusableView()
        }
        header.configure(title: visibleCategories[indexPath.section].title)
        return header
    }
}

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let availableWidth = collectionView.bounds.width - 16 * 2 - 9
        return CGSize(width: floor(availableWidth / 2), height: 148)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 0, left: 16, bottom: 16, right: 16)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        9
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        0
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 46)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemAt indexPath: IndexPath,
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        let tracker = tracker(at: indexPath)
        return UIContextMenuConfiguration(identifier: indexPath as NSIndexPath, previewProvider: nil) { [weak self] _ in
            let edit = UIAction(title: L10n.edit) { _ in
                AnalyticsService.report(event: .click, item: .edit)
                let isHabit = !tracker.schedule.isEmpty
                self?.showNewTracker(
                    isHabit: isHabit,
                    tracker: tracker,
                    categoryTitle: self?.trackerStore.categoryTitle(for: tracker.id)
                )
            }
            let delete = UIAction(title: L10n.delete, attributes: .destructive) { _ in
                AnalyticsService.report(event: .click, item: .delete)
                self?.confirmDelete(tracker)
            }
            return UIMenu(children: [edit, delete])
        }
    }
}

extension TrackersViewController: TrackerCellDelegate {
    func trackerCellDidTapComplete(_ cell: TrackerCell) {
        AnalyticsService.report(event: .click, item: .track)
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        guard !isFutureDate(currentDate) else { return }

        let tracker = tracker(at: indexPath)
        if completedTrackerIDs.contains(tracker.id) {
            recordStore.deleteRecord(trackerId: tracker.id, date: currentDate)
        } else {
            recordStore.addRecord(TrackerRecord(trackerId: tracker.id, date: currentDate))
        }
        completedTrackers = recordStore.fetchRecords()
        reloadCompletedIDs()
        if currentFilter.isRestrictive {
            reloadVisibleCategories()
        } else {
            cell.updateCompletion(
                completedDays: completedDays(for: tracker.id),
                isCompleted: completedTrackerIDs.contains(tracker.id)
            )
        }
    }
}

extension TrackersViewController: NewTrackerViewControllerDelegate {
    func didCreateTracker(_ tracker: Tracker, categoryTitle: String) {
        trackerStore.addTracker(tracker, categoryTitle: categoryTitle)
    }

    func didUpdateTracker(_ tracker: Tracker, categoryTitle: String) {
        trackerStore.updateTracker(tracker, categoryTitle: categoryTitle)
    }
}

extension TrackersViewController: TrackerStoreDelegate {
    func storeDidUpdate() {
        reloadFromStore()
    }
}

extension TrackersViewController: FiltersViewControllerDelegate {
    func didSelectFilter(_ filter: TrackerFilter) {
        currentFilter = filter
        if filter == .today {
            currentDate = Date()
            datePicker.date = currentDate
        }
        reloadVisibleCategories()
    }
}
