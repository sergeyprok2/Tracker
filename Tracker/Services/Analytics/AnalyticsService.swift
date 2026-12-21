import AppMetricaCore

/// Сервис отправки аналитических событий в AppMetrica.
final class AnalyticsService: AnalyticsServiceProtocol {

    // MARK: - Public Methods

    func report(
        event: AnalyticsEvent,
        screen: AnalyticsScreen,
        item: AnalyticsItem? = nil
    ) {
        var parameters = [
            "event": event.rawValue,
            "screen": screen.rawValue
        ]

        if let item {
            parameters["item"] = item.rawValue
        }
        
        print("AppMetrica: \(parameters)") // выводим в консоль те же поля, которые отправляем.

        AppMetrica.reportEvent(
            name: "MainScreen",
            parameters: parameters,
            onFailure: { error in
                print("Analytics error: \(error)")
            }
        )
    }
}
