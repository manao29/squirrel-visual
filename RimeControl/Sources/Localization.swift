import Foundation

enum UILanguage: String, CaseIterable, Identifiable {
    case auto = "auto"
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"

    var id: String { rawValue }

    var isTraditional: Bool {
        switch self {
        case .zhHant:
            return true
        case .zhHans:
            return false
        case .auto:
            let pref = Locale.preferredLanguages.first ?? ""
            return pref.contains("Hant") || pref.contains("TW") || pref.contains("HK") || pref.contains("MO")
        }
    }

    func t(_ hans: String, _ hant: String) -> String {
        isTraditional ? hant : hans
    }

    static func load(from rimeDir: String) -> UILanguage {
        let path = (rimeDir as NSString).appendingPathComponent("ui_language.txt")
        guard let raw = try? String(contentsOfFile: path, encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines),
              let lang = UILanguage(rawValue: raw) else {
            return .auto
        }
        return lang
    }

    func save(to rimeDir: String) {
        let path = (rimeDir as NSString).appendingPathComponent("ui_language.txt")
        try? self.rawValue.write(toFile: path, atomically: true, encoding: .utf8)
    }
}
