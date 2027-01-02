import Foundation

#if canImport(AppMetricaCore)
import AppMetricaCore
#endif

enum AnalyticsEvent: String {
    case open
    case close
    case click
}

enum AnalyticsItem: String {
    case addTrack = "add_track"
    case track
    case filter
    case edit
    case delete
}

enum AnalyticsService {
    static func activate() {
        #if canImport(AppMetricaCore)
        guard !Constants.appMetricaAPIKey.isEmpty,
              let configuration = AppMetricaConfiguration(apiKey: Constants.appMetricaAPIKey) else { return }
        AppMetrica.activate(with: configuration)
        #endif
    }

    static func report(event: AnalyticsEvent, screen: String = "Main", item: AnalyticsItem? = nil) {
        var params: [AnyHashable: Any] = [
            "event": event.rawValue,
            "screen": screen
        ]
        if let item {
            params["item"] = item.rawValue
        }
        print("Analytics:", params)
        #if canImport(AppMetricaCore)
        AppMetrica.reportEvent(name: event.rawValue, parameters: params)
        #endif
    }
}
