import Foundation

enum AppLocalization {
    static func string(_ key: String, locale: AppLocale) -> String {
        guard let path = Bundle.main.path(forResource: locale.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return key
        }
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }
}

extension AppState {
    func localized(_ key: String) -> String {
        AppLocalization.string(key, locale: appLocale)
    }
}
