
//

import XCTest
import SnapshotTesting
import UIKit // Нужен для работы с навигацией и календарём.
@testable import Tracker // Даёт тесту доступ к контроллерам приложения.

final class TrackerTests: XCTestCase {
    
    @MainActor
    func testTrackersScreenInLightMode() throws {
        let tabBarController = TabBarController() // Открываем главный экран вместе с нижними вкладками.
        tabBarController.loadViewIfNeeded() // Загружаем экран, чтобы контроллер создал вкладки.
        
        let navigationController = try XCTUnwrap(tabBarController.selectedViewController as? UINavigationController)
        let trackersViewController = try XCTUnwrap(navigationController.topViewController as? TrackersViewController)
        trackersViewController.loadViewIfNeeded() // Загружаем экран «Трекеры», чтобы он создал календарь.
        
        let datePicker = try XCTUnwrap(trackersViewController.navigationItem.rightBarButtonItem?.customView as? UIDatePicker)
        let fixedDate = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 12)))
        datePicker.setDate(fixedDate, animated: false) // Показываем одну и ту же дату при каждом запуске.
        datePicker.sendActions(for: .valueChanged) // Экран обновляет список так, будто дату выбрали вручную.
        
        assertSnapshot(of: tabBarController, as: .image(traits: .init(userInterfaceStyle: .light)), record: .missing) // Записываем PNG только при отсутствии эталона.
    }
    
    @MainActor
    func testTrackersScreenInDarkMode() throws { // Отдельное имя теста даёт отдельный эталонный PNG.
        let tabBarController = TabBarController()
        tabBarController.loadViewIfNeeded()

        let navigationController = try XCTUnwrap(tabBarController.selectedViewController as? UINavigationController)
        let trackersViewController = try XCTUnwrap(navigationController.topViewController as? TrackersViewController)
        trackersViewController.loadViewIfNeeded()

        let datePicker = try XCTUnwrap(trackersViewController.navigationItem.rightBarButtonItem?.customView as? UIDatePicker)
        let fixedDate = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 12)))
        datePicker.setDate(fixedDate, animated: false)
        datePicker.sendActions(for: .valueChanged)

        assertSnapshot(of: tabBarController, as: .image(traits: .init(userInterfaceStyle: .dark)), record: .missing) // Снимаем тёмную тему и записываем PNG только при отсутствии эталона.
    }

    
}
