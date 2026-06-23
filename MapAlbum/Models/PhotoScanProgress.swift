import Foundation

struct PhotoScanProgress: Equatable {
    let scannedCount: Int
    let totalCount: Int
    let locatedPhotoCount: Int

    static let empty = PhotoScanProgress(
        scannedCount: 0,
        totalCount: 0,
        locatedPhotoCount: 0
    )

    var progress: Double {
        totalCount == 0 ? 0 : Double(scannedCount) / Double(totalCount)
    }
}
