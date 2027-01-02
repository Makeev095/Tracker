import Foundation

enum TrackerFilter: Int {
    case all
    case today
    case completed
    case uncompleted

    var title: String {
        switch self {
        case .all: return L10n.filterAll
        case .today: return L10n.filterToday
        case .completed: return L10n.filterCompleted
        case .uncompleted: return L10n.filterUncompleted
        }
    }

    var isRestrictive: Bool {
        self == .completed || self == .uncompleted
    }
}
