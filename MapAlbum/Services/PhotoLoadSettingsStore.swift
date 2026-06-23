import Foundation

struct PhotoLoadSettingsStore {
    private let userDefaults: UserDefaults
    private let loadModeKey = "photoLoadMode"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    var loadMode: PhotoLoadMode {
        get {
            guard
                let rawValue = userDefaults.string(forKey: loadModeKey),
                let mode = PhotoLoadMode(rawValue: rawValue)
            else {
                return .quick1000
            }

            return mode
        }
        set {
            userDefaults.set(newValue.rawValue, forKey: loadModeKey)
        }
    }
}
