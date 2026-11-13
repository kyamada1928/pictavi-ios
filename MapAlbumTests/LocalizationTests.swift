import XCTest
@testable import MapAlbum

final class LocalizationTests: XCTestCase {
    private let appBundle = Bundle(for: PhotoMapViewModel.self)

    func testAppShipsJapaneseAndEnglish() {
        XCTAssertTrue(appBundle.localizations.contains("ja"))
        XCTAssertTrue(appBundle.localizations.contains("en"))
    }

    func testUnsupportedPreferredLanguagesFallBackToEnglish() {
        let available = ["ja", "en"]

        XCTAssertEqual(Bundle.preferredLocalizations(from: available, forPreferences: ["ja-JP"]).first, "ja")
        XCTAssertEqual(Bundle.preferredLocalizations(from: available, forPreferences: ["en-GB"]).first, "en")
        XCTAssertEqual(Bundle.preferredLocalizations(from: available, forPreferences: ["fr-FR", "ja-JP"]).first, "ja")
        XCTAssertEqual(appBundle.developmentLocalization, "en")
    }

    func testEveryJapaneseStringHasAnEnglishTranslation() throws {
        let japanese = try strings(table: "Localizable", localization: "ja")
        let english = try strings(table: "Localizable", localization: "en")
        let englishPlurals = try pluralKeys(localization: "en")
        let untranslated: Set = ["PicTavi", "OK", "%lld"]

        let missing = Set(japanese.keys).subtracting(english.keys).subtracting(englishPlurals).subtracting(untranslated)
        XCTAssertEqual(missing, [])
    }

    func testEnglishStringsContainNoJapanese() throws {
        let english = try strings(table: "Localizable", localization: "en")
            .merging(try strings(table: "InfoPlist", localization: "en")) { first, _ in first }

        let leftovers = english.filter { $0.value.range(of: "[ぁ-んァ-ヶ一-龠]", options: .regularExpression) != nil }
        XCTAssertEqual(leftovers, [:])
    }

    func testHomeScreenNameIsPicTaviInEveryLanguage() throws {
        XCTAssertEqual(appBundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, "PicTavi")
        for localization in ["ja", "en"] {
            let info = try strings(table: "InfoPlist", localization: localization)
            XCTAssertEqual(info["CFBundleDisplayName", default: "PicTavi"], "PicTavi", localization)
        }
    }

    /// Crash reports and analytics on the device show the executable and bundle name.
    func testProcessAndBundleNamesUseCurrentAppName() {
        XCTAssertEqual(appBundle.object(forInfoDictionaryKey: "CFBundleName") as? String, "PicTavi")
        XCTAssertEqual(appBundle.object(forInfoDictionaryKey: "CFBundleExecutable") as? String, "PicTavi")
        XCTAssertEqual(appBundle.bundleURL.lastPathComponent, "PicTavi.app")
    }

    func testPermissionDescriptionsAreLocalized() throws {
        for localization in ["ja", "en"] {
            let info = try strings(table: "InfoPlist", localization: localization)
            XCTAssertFalse(info["NSPhotoLibraryUsageDescription", default: ""].isEmpty, localization)
            XCTAssertFalse(info["NSLocationWhenInUseUsageDescription", default: ""].isEmpty, localization)
        }
    }

    private func strings(table: String, localization: String) throws -> [String: String] {
        let url = try XCTUnwrap(appBundle.url(forResource: table, withExtension: "strings", subdirectory: nil, localization: localization))
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    private func pluralKeys(localization: String) throws -> Set<String> {
        guard let url = appBundle.url(forResource: "Localizable", withExtension: "stringsdict", subdirectory: nil, localization: localization) else {
            return []
        }
        return Set((NSDictionary(contentsOf: url) as? [String: Any] ?? [:]).keys)
    }
}
