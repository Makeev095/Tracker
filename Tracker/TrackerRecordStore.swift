import UIKit
import CoreData

final class TrackerRecordStore {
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

    func fetchRecords() -> [TrackerRecord] {
        let request = TrackerRecordCoreData.fetchRequest()
        let result = (try? context.fetch(request)) ?? []
        return result.compactMap { entity in
            guard let trackerId = entity.trackerId, let date = entity.date else { return nil }
            return TrackerRecord(trackerId: trackerId, date: date)
        }
    }

    func addRecord(_ record: TrackerRecord) {
        let entity = TrackerRecordCoreData(context: context)
        entity.trackerId = record.trackerId
        entity.date = record.date
        entity.tracker = fetchTracker(id: record.trackerId)
        save()
    }

    func deleteRecord(trackerId: UUID, date: Date) {
        let request = TrackerRecordCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "trackerId == %@", trackerId as CVarArg)
        let records = (try? context.fetch(request)) ?? []
        records
            .filter { entity in
                guard let recordDate = entity.date else { return false }
                return Calendar.current.isDate(recordDate, inSameDayAs: date)
            }
            .forEach { context.delete($0) }
        save()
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
