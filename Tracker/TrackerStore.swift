import UIKit
import CoreData

protocol TrackerStoreDelegate: AnyObject {
    func storeDidUpdate()
}

final class TrackerStore: NSObject {
    weak var delegate: TrackerStoreDelegate?

    private let context: NSManagedObjectContext
    private let categoryStore: TrackerCategoryStore
    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCoreData> = {
        let request = TrackerCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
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
        let context = appDelegate.persistentContainer.viewContext
        self.init(context: context, categoryStore: TrackerCategoryStore(context: context))
    }

    init(context: NSManagedObjectContext, categoryStore: TrackerCategoryStore) {
        self.context = context
        self.categoryStore = categoryStore
        super.init()
        _ = fetchedResultsController
    }

    func addTracker(_ tracker: Tracker, categoryTitle: String) {
        let category = categoryStore.fetchOrCreateCategory(title: categoryTitle)
        let entity = TrackerCoreData(context: context)
        fill(entity, with: tracker)
        entity.category = category
        save()
    }

    func updateTracker(_ tracker: Tracker, categoryTitle: String) {
        guard let entity = fetchTracker(id: tracker.id) else { return }
        fill(entity, with: tracker)
        entity.category = categoryStore.fetchOrCreateCategory(title: categoryTitle)
        save()
    }

    func deleteTracker(id: UUID) {
        guard let entity = fetchTracker(id: id) else { return }
        context.delete(entity)
        save()
    }

    func categoryTitle(for trackerId: UUID) -> String? {
        fetchTracker(id: trackerId)?.category?.title
    }

    private func fill(_ entity: TrackerCoreData, with tracker: Tracker) {
        entity.id = tracker.id
        entity.name = tracker.name
        entity.emoji = tracker.emoji
        entity.colorHex = tracker.color.hexString
        entity.schedule = tracker.schedule
            .sorted { $0.rawValue < $1.rawValue }
            .map { String($0.rawValue) }
            .joined(separator: ",")
    }

    private func fetchTracker(id: UUID) -> TrackerCoreData? {
        let request = TrackerCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func save() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}

extension TrackerStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.storeDidUpdate()
    }
}
