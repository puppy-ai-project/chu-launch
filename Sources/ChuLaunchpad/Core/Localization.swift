import Foundation

// MARK: - 应用支持语言
enum AppLanguage: String, CaseIterable, Codable, Sendable {
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case en = "en"

    static let fallbackLanguage: AppLanguage = .en
    static let defaultsKey = "chu.launchpad.language"

    /// 根据系统首选语言列表推断默认语言；未匹配到支持语言时回退为英文
    static func resolveDefault(preferredLanguages: [String] = Locale.preferredLanguages) -> AppLanguage {
        for raw in preferredLanguages {
            let normalized = raw.lowercased().replacingOccurrences(of: "_", with: "-")
            if normalized.hasPrefix("zh-hant") || normalized.hasPrefix("zh-tw")
                || normalized.hasPrefix("zh-hk") || normalized.hasPrefix("zh-mo") {
                return .zhHant
            }
            if normalized.hasPrefix("zh-hans") || normalized.hasPrefix("zh-cn")
                || normalized.hasPrefix("zh-sg") || normalized == "zh" || normalized.hasPrefix("zh-") {
                return .zhHans
            }
            if normalized == "en" || normalized.hasPrefix("en-") {
                return .en
            }
        }
        return fallbackLanguage
    }

    var displayName: String {
        switch self {
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .en: return "English"
        }
    }
}

extension Notification.Name {
    static let chuLanguageDidChange = Notification.Name("com.withqq.chu-launchpad.languageDidChange")
}

// MARK: - 线程安全多语言加载器（优先读取 .lproj/Localizable.strings，并支持开发/测试回退）
enum L10n {
    private final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var language: AppLanguage
        private var tableCache: [AppLanguage: [String: String]] = [:]

        init() {
            if let raw = UserDefaults.standard.string(forKey: AppLanguage.defaultsKey),
               let saved = AppLanguage(rawValue: raw) {
                language = saved
            } else {
                language = AppLanguage.resolveDefault()
            }
        }

        func current() -> AppLanguage {
            lock.lock(); defer { lock.unlock() }
            return language
        }

        func set(_ newValue: AppLanguage, persist: Bool = true) -> Bool {
            lock.lock()
            let changed = language != newValue
            language = newValue
            lock.unlock()
            if persist {
                UserDefaults.standard.set(newValue.rawValue, forKey: AppLanguage.defaultsKey)
            }
            return changed
        }

        func reloadTables() {
            lock.lock(); defer { lock.unlock() }
            tableCache.removeAll()
        }

        func string(for key: String, language overrideLanguage: AppLanguage? = nil) -> String {
            let lang = overrideLanguage ?? current()
            let table = loadTable(for: lang)
            if let value = table[key] { return value }
            if lang != .fallbackLanguage, let fallback = loadTable(for: .fallbackLanguage)[key] {
                return fallback
            }
            return key
        }

        private func loadTable(for lang: AppLanguage) -> [String: String] {
            lock.lock()
            if let cached = tableCache[lang] {
                lock.unlock()
                return cached
            }
            lock.unlock()

            let loaded = Self.readStringsTable(for: lang)
            lock.lock()
            tableCache[lang] = loaded
            lock.unlock()
            return loaded
        }

        private static func readStringsTable(for lang: AppLanguage) -> [String: String] {
            // 1. 优先从应用 Bundle 的 <lang>.lproj/Localizable.strings 读取
            if let path = Bundle.main.path(forResource: lang.rawValue, ofType: "lproj"),
               let bundle = Bundle(path: path),
               let url = bundle.url(forResource: "Localizable", withExtension: "strings"),
               let dict = NSDictionary(contentsOf: url) as? [String: String] {
                return dict
            }
            // 2. 兼容开发或回归测试直接从仓库 Resources 目录读取
            let fm = FileManager.default
            let candidates = [
                URL(fileURLWithPath: fm.currentDirectoryPath)
                    .appendingPathComponent("Resources/\(lang.rawValue).lproj/Localizable.strings"),
                Bundle.main.bundleURL
                    .appendingPathComponent("Contents/Resources/\(lang.rawValue).lproj/Localizable.strings")
            ]
            for url in candidates where fm.fileExists(atPath: url.path) {
                if let dict = NSDictionary(contentsOf: url) as? [String: String] {
                    return dict
                }
            }
            return [:]
        }
    }

    private static let state = State()

    static var currentLanguage: AppLanguage {
        state.current()
    }

    static func setLanguage(_ language: AppLanguage, persist: Bool = true) {
        let changed = state.set(language, persist: persist)
        if changed {
            NotificationCenter.default.post(name: .chuLanguageDidChange, object: language)
        }
    }

    static func t(_ key: String, language: AppLanguage? = nil) -> String {
        state.string(for: key, language: language)
    }

    static func f(_ key: String, _ args: CVarArg...) -> String {
        let format = t(key)
        return String(format: format, locale: Locale(identifier: currentLanguage.rawValue), arguments: args)
    }
}
