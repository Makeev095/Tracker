import UIKit
import CoreData

protocol TrackerCategoryStoreDelegate: AnyObject {
    func storeDidUpdate()
}

final class TrackerCategoryStore: NSObject {
    weak var delegate: TrackerCategoryStoreDelegate?

    private let context: NSManagedObjectContext
    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCategoryCoreData> = {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
        let controller = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        controller.delegate = self
        try? controller.performFetch()
        return controller
    }()

    convenience override init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("AppDelegate is unavailable")
        }
        self.init(context: appDelegate.persistentContainer.viewContext)
    }

    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        _ = fetchedResultsController
    }

    func fetchCategories() -> [TrackerCategory] {
        let result = fetchedResultsController.fetchedObjects ?? []
        return result.compactMap { category in
            guard let title = category.title else { return nil }
            let trackers = (category.trackers as? Set<TrackerCoreData>)?
                .compactMap(makeTracker) ?? []
            return TrackerCategory(
                title: title,
                trackers: trackers.sorted { $0.name < $1.name }
            )
        }
    }

    func addCategory(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if fetchCategory(title: trimmed) != nil { return }
        let category = TrackerCategoryCoreData(context: context)
        category.title = trimmed
        save()
    }

    func fetchCategory(title: String) -> TrackerCategoryCoreData? {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "title == %@", title)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    func fetchOrCreateCategory(title: String) -> TrackerCategoryCoreData {
        if let existing = fetchCategory(title: title) {
            return existing
        }
        let category = TrackerCategoryCoreData(context: context)
        category.title = title
        return category
    }

    private func makeTracker(_ entity: TrackerCoreData) -> Tracker? {
        guard
            let id = entity.id,
            let name = entity.name,
            let emoji = entity.emoji,
            let color = UIColor(hexString: entity.colorHex ?? "")
        else { return nil }

        let schedule = Set(
            (entity.schedule ?? "")
                .split(separator: ",")
                .compactMap { Int($0) }
                .compactMap(WeekDay.init(rawValue:))
        )
        return Tracker(id: id, name: name, color: color, emoji: emoji, schedule: schedule)
    }

    private func save() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.storeDidUpdate()
    }
}
