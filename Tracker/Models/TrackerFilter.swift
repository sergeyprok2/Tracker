import Foundation

/// Определяет доступные варианты фильтрации трекеров.
enum TrackerFilter: CaseIterable {

    /// Все доступные трекеры.
    case all

    /// Трекеры, запланированные на сегодня.
    case today

    /// Завершённые трекеры.
    case completed

    /// Незавершённые трекеры.
    case uncompleted

    // MARK: - Properties

    /// Локализованное название фильтра.
    var title: String {
        switch self {
        case .all:
            return NSLocalizedString("filters.all", comment: "")
        case .today:
            return NSLocalizedString("filters.today", comment: "")
        case .completed:
            return NSLocalizedString("filters.completed", comment: "")
        case .uncompleted:
            return NSLocalizedString("filters.uncompleted", comment: "")
        }
    }
}
