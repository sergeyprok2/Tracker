


import Foundation

enum TrackerDaysFormatter {
    static func text(for count: Int) -> String {
        let format = NSLocalizedString("tracker.days.count", comment: "Количество выполненных дней трекера")
        return String.localizedStringWithFormat(format, count)
    }
}
