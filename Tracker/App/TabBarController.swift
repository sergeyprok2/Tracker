//
//  TabBarController.swift
//  Tracker
//

import UIKit

/// Корневой контроллер нижней панели вкладок (Tab Bar): объединяет вкладки «Трекеры» и «Статистика»
final class TabBarController: UITabBarController {
    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupAppearance()
        setupViewControllers()
    }

    // MARK: - Private Methods

    /// Настройка внешнего вида и стилей таб-бара
    private func setupAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor { traits in // Фон панели теперь зависит от темы.
            if traits.userInterfaceStyle == .dark {
                return .whiteNight // Берём тот же цвет, что и для фона экрана «Трекеры».
            }
            return .white // Сохраняем исходный фон панели в светлой теме.
        }
        // Серый цвет для неактивной вкладки и синий для активной
        let normalColor = UIColor(named: "Gray [day]") ?? UIColor(named: "Gray1") ?? .systemGray
        let selectedColor = UIColor(named: "Blue [day]") ?? UIColor(named: "Blue1") ?? .systemBlue

        let itemAppearances = [
            appearance.stackedLayoutAppearance,
            appearance.inlineLayoutAppearance,
            appearance.compactInlineLayoutAppearance
        ]

        for itemAppearance in itemAppearances {
            itemAppearance.normal.iconColor = normalColor
            itemAppearance.normal.titleTextAttributes = [.foregroundColor: normalColor]

            itemAppearance.selected.iconColor = selectedColor
            itemAppearance.selected.titleTextAttributes = [.foregroundColor: selectedColor]
        }

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = normalColor
    }

    /// Инициализация, сборка MVP-связей и назначение дочерних контроллеров
    private func setupViewControllers() {
        let normalColor = UIColor(named: "Gray1") ?? .systemGray
        let selectedColor = UIColor(named: "Blue1") ?? .systemBlue

        let trackersViewController = TrackersViewController()
        let trackersNavigationController = UINavigationController(rootViewController: trackersViewController)
        trackersNavigationController.tabBarItem = UITabBarItem(
            title: NSLocalizedString("trackers.title", comment: ""), // название вкладки «Трекеры»
            image: UIImage(named: "trackers")?.withTintColor(normalColor, renderingMode: .alwaysOriginal),
            selectedImage: UIImage(named: "trackers")?.withTintColor(selectedColor, renderingMode: .alwaysOriginal)
        )
        // явно задаём серый цвет текста для неактивного состояния и синий для выбранного
        trackersNavigationController.tabBarItem.setTitleTextAttributes([.foregroundColor: normalColor], for: .normal)
        trackersNavigationController.tabBarItem.setTitleTextAttributes([.foregroundColor: selectedColor], for: .selected)

        let statisticsViewController = StatisticsViewController()
        let statisticsNavigationController = UINavigationController(rootViewController: statisticsViewController)
        statisticsNavigationController.tabBarItem = UITabBarItem(
            title: NSLocalizedString("statistics.title", comment: ""), // название вкладки «Статистика»
            image: UIImage(named: "statistics")?.withTintColor(normalColor, renderingMode: .alwaysOriginal),
            selectedImage: UIImage(named: "statistics")?.withTintColor(selectedColor, renderingMode: .alwaysOriginal)
        )
        // явно задаём серый цвет текста для слова «Статистика»
        statisticsNavigationController.tabBarItem.setTitleTextAttributes([.foregroundColor: normalColor], for: .normal)
        statisticsNavigationController.tabBarItem.setTitleTextAttributes([.foregroundColor: selectedColor], for: .selected)

        self.viewControllers = [trackersNavigationController, statisticsNavigationController]
    }
}
