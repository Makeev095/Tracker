import UIKit
import CoreData

final class TrackerCategoryStore {
    private let context: NSManagedObjectContext

    convenience init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("AppDelegate is unavailable")
        }
        self.init(context: appDelegate.persistentContainer.viewContext)
    }

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func fetchCategories() -> [TrackerCategory] {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
        let result = (try? context.fetch(request)) ?? []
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

    func ensureDefaultCategory(title: String) {
        if fetchCategory(title: title) == nil {
            let category = TrackerCategoryCoreData(context: context)
            category.title = title
            save()
        }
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
