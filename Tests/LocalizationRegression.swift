import Foundation

@main struct LocalizationRegression {
    static func main() throws {
        // 1. 校验三份 .lproj/Localizable.strings 存在且所有 key 完全一致
        let fm = FileManager.default
        let root = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Resources")
        var tables: [AppLanguage: [String: String]] = [:]
        for lang in AppLanguage.allCases {
            let url = root.appendingPathComponent("\(lang.rawValue).lproj/Localizable.strings")
            precondition(fm.fileExists(atPath: url.path), "missing Localizable.strings for \(lang.rawValue)")
            guard let dict = NSDictionary(contentsOf: url) as? [String: String], !dict.isEmpty else {
                fatalError("failed to parse Localizable.strings for \(lang.rawValue)")
            }
            tables[lang] = dict
        }

        let baseKeys = Set(tables[.zhHans]!.keys)
        for lang in AppLanguage.allCases {
            let keys = Set(tables[lang]!.keys)
            precondition(keys == baseKeys, "key mismatch for \(lang.rawValue): missing=\(baseKeys.subtracting(keys)), extra=\(keys.subtracting(baseKeys))")
        }

        // 2. 校验系统环境语言推断与英文默认兜底
        precondition(AppLanguage.resolveDefault(preferredLanguages: ["zh-Hans-CN", "en-US"]) == .zhHans, "zh-Hans resolves to zhHans")
        precondition(AppLanguage.resolveDefault(preferredLanguages: ["zh-Hant-TW", "en-US"]) == .zhHant, "zh-Hant resolves to zhHant")
        precondition(AppLanguage.resolveDefault(preferredLanguages: ["zh-HK"]) == .zhHant, "zh-HK resolves to zhHant")
        precondition(AppLanguage.resolveDefault(preferredLanguages: ["en-US"]) == .en, "en-US resolves to en")
        precondition(AppLanguage.resolveDefault(preferredLanguages: ["ja-JP", "fr-FR"]) == .en, "unsupported locale falls back to en")
        precondition(AppLanguage.resolveDefault(preferredLanguages: []) == .en, "empty preferredLanguages falls back to en")

        // 3. 校验运行时切换语言与格式化输出
        let original = L10n.currentLanguage
        defer { L10n.setLanguage(original, persist: false) }

        L10n.setLanguage(.zhHans, persist: false)
        precondition(L10n.t("settings.title") == "设置")
        precondition(L10n.f("main.selection.count", 3) == "已选择 3 个应用")

        L10n.setLanguage(.zhHant, persist: false)
        precondition(L10n.t("settings.title") == "設定")
        precondition(L10n.f("main.selection.count", 3) == "已選擇 3 個應用程式")

        L10n.setLanguage(.en, persist: false)
        precondition(L10n.t("settings.title") == "Settings")
        precondition(L10n.f("main.selection.count", 3) == "3 selected")

        print("Localization regression checks passed")
    }
}
