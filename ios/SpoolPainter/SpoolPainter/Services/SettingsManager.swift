import Foundation

class SettingsManager {
    static let shared = SettingsManager()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let spoolmanUrl = "spoolman_url"
        static let spoolmanSort = "spoolman_sort"
    }

    var spoolmanUrl: String {
        get { defaults.string(forKey: Keys.spoolmanUrl) ?? "http://192.168.1." }
        set { defaults.set(newValue, forKey: Keys.spoolmanUrl) }
    }

    var spoolmanSortBy: String {
        get { defaults.string(forKey: Keys.spoolmanSort) ?? "" }
        set { defaults.set(newValue, forKey: Keys.spoolmanSort) }
    }
}
