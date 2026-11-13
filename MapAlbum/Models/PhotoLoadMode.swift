import Foundation

enum PhotoLoadMode: String, Codable, CaseIterable, Identifiable {
    case quick1000
    case fullScan

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quick1000:
            return String(localized: "高速モード")
        case .fullScan:
            return String(localized: "全件スキャン")
        }
    }

    var summary: String {
        switch self {
        case .quick1000:
            return String(localized: "最近の位置情報つき写真1000枚を表示します。")
        case .fullScan:
            return String(localized: "写真ライブラリ全体を端末内でスキャンします。")
        }
    }
}
