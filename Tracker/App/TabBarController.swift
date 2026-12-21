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
    
    private func makeNavigationController(rootViewController: UIViewController, title: String, image: UIImage?) -> UINavigationController {
        
        let normalColor = UIColor(named: "Gray1") ?? .systemGray
        let selectedColor = UIColor(named: "Blue1") ?? .systemBlue
        
        let navigationController = UINavigationController(rootViewController: rootViewController)

        navigationController.tabBarItem = UITabBarItem(title: title, image: image?.withTintColor(normalColor, renderingMode: .alwaysOriginal), selectedImage: image?.withTintColor(selectedColor, renderingMode: .alwaysOriginal))

        // явно задаём серый цвет текста для неактивного состояния и синий для выбранного
        navigationController.tabBarItem.setTitleTextAttributes([.foregroundColor: normalColor], for: .normal)
        navigationController.tabBarItem.setTitleTextAttributes([.foregroundColor: selectedColor], for: .selected)
        return navigationController
    }
    
    private func setupViewControllers() {viewControllers = [
            makeNavigationController(
                rootViewController: TrackersViewController(),
                title: NSLocalizedString("trackers.title", comment: ""),
                image: UIImage(named: "trackers")
            ),
            makeNavigationController(
                rootViewController: StatisticsViewController(),
                title: NSLocalizedString("statistics.title", comment: ""),
                image: UIImage(named: "statistics")
            )
        ]
    }
}
