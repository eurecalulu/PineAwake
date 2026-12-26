import Foundation

enum Language: String, CaseIterable {
    case system, chinese, english

    static var saved: Language {
        get { Language(rawValue: UserDefaults.standard.string(forKey: "language") ?? "") ?? .system }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "language") }
    }

    func resolved(_ preferred: [String] = Locale.preferredLanguages) -> Language {
        guard self == .system else { return self }
        for identifier in preferred {
            switch Locale.Language(identifier: identifier).languageCode?.identifier {
            case "zh": return .chinese
            case "en": return .english
            default: continue
            }
        }
        return .english
    }

    func text(_ zh: String, _ en: String) -> String { self == .chinese ? zh : en }

    func duration(_ minutes: Int) -> String {
        if minutes == 0 { return text("不限时", "No limit") }
        if minutes % 60 == 0 {
            let hours = minutes / 60
            return text("\(hours) 小时", hours == 1 ? "1 hour" : "\(hours) hours")
        }
        return text("\(minutes) 分钟", "\(minutes) min")
    }

    func status(active: Bool, minutes: Int) -> String {
        let state = active ? text("已开启", "On") : text("已关闭 · 右键开启", "Off · Right-click to start")
        return text("常亮小树", "PineAwake") + " · " + state + " · " + duration(minutes)
    }
}
