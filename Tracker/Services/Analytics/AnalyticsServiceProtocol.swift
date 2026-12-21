/// Протокол сервиса отправки аналитических событий.
protocol AnalyticsServiceProtocol {
    func report(
        event: AnalyticsEvent,
        screen: AnalyticsScreen,
        item: AnalyticsItem?
    )
}
