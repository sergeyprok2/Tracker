//
//  TrackerFilter.swift
//  Tracker
//

import Foundation

/// Варианты фильтрации трекеров на главном экране
enum TrackerFilter: CaseIterable {
    case all // все трекеры
    case today // трекеры на сегодня
    case completed // завершённые
    case uncompleted // незавершённые

    // MARK: - Properties

    // Возвращает название пункта на выбранном языке приложения.
    var title: String {
        switch self {
        case .all: return NSLocalizedString("filters.all", comment: "") // «Все трекеры».
        case .today: return NSLocalizedString("filters.today", comment: "") // «Трекеры на сегодня».
        case .completed: return NSLocalizedString("filters.completed", comment: "") // «Завершённые».
        case .uncompleted: return NSLocalizedString("filters.uncompleted", comment: "") // «Незавершённые».
        }
    }

}
