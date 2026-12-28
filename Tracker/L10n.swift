import Foundation

enum L10n {
    static let trackersTitle = String(localized: "trackers.title")
    static let statisticsTitle = String(localized: "statistics.title")
    static let filtersButton = String(localized: "filters.button")
    static let filtersTitle = String(localized: "filters.title")
    static let emptyTrackers = String(localized: "trackers.empty")
    static let emptySearch = String(localized: "trackers.emptySearch")
    static let emptyStatistics = String(localized: "statistics.empty")
    static let statisticsCompleted = String(localized: "statistics.completed")
    static let edit = String(localized: "context.edit")
    static let delete = String(localized: "context.delete")
    static let deleteConfirm = String(localized: "delete.confirm")
    static let cancel = String(localized: "common.cancel")
    static let filterAll = String(localized: "filters.all")
    static let filterToday = String(localized: "filters.today")
    static let filterCompleted = String(localized: "filters.completed")
    static let filterUncompleted = String(localized: "filters.uncompleted")

    static func daysCount(_ count: Int) -> String {
        String.localizedStringWithFormat(String(localized: "days.count"), count)
    }
}
