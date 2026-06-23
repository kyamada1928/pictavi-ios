import Foundation
import Photos

struct PhotoLibraryService {
    typealias ScanProgressHandler = @Sendable (PhotoScanProgress) -> Void

    func currentAuthorizationStatus() -> PHAuthorizationStatus {
        PHPhotoLibrary.authorizationStatus(for: .readWrite)
    }

    func requestAuthorization() async -> PHAuthorizationStatus {
        await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }

    func fetchLocationPhotos(limit: Int = DesignConstants.Performance.photoFetchLimit) async -> [PhotoAssetItem] {
        await Task.detached(priority: .userInitiated) {
            let options = PHFetchOptions()
            options.sortDescriptors = [
                NSSortDescriptor(key: "creationDate", ascending: false)
            ]
            let assets = PHAsset.fetchAssets(with: .image, options: options)
            var items: [PhotoAssetItem] = []
            items.reserveCapacity(min(assets.count, limit))

            assets.enumerateObjects { asset, _, stop in
                guard asset.location != nil else { return }

                items.append(PhotoAssetItem(asset: asset))
                if items.count >= limit {
                    stop.pointee = true
                }
            }

            return items
        }.value
    }

    func scanLocationPhotoIndex(
        progressHandler: @escaping ScanProgressHandler
    ) async throws -> [PhotoIndexRecord] {
        try await Task.detached(priority: .userInitiated) {
            let options = PHFetchOptions()
            options.sortDescriptors = [
                NSSortDescriptor(key: "creationDate", ascending: false)
            ]
            let assets = PHAsset.fetchAssets(with: .image, options: options)
            let totalCount = assets.count
            var records: [PhotoIndexRecord] = []
            records.reserveCapacity(min(totalCount, DesignConstants.Performance.fullScanInitialRecordCapacity))

            var scannedCount = 0
            var wasCancelled = false
            let indexedAt = Date()

            progressHandler(
                PhotoScanProgress(
                    scannedCount: 0,
                    totalCount: totalCount,
                    locatedPhotoCount: 0
                )
            )

            assets.enumerateObjects { asset, _, stop in
                if Task.isCancelled {
                    wasCancelled = true
                    stop.pointee = true
                    return
                }

                scannedCount += 1

                if asset.location != nil {
                    records.append(PhotoIndexRecord(asset: asset, lastIndexedAt: indexedAt))
                }

                if scannedCount % DesignConstants.Performance.fullScanProgressUpdateInterval == 0
                    || scannedCount == totalCount {
                    progressHandler(
                        PhotoScanProgress(
                            scannedCount: scannedCount,
                            totalCount: totalCount,
                            locatedPhotoCount: records.count
                        )
                    )
                }
            }

            if wasCancelled || Task.isCancelled {
                throw CancellationError()
            }

            progressHandler(
                PhotoScanProgress(
                    scannedCount: totalCount,
                    totalCount: totalCount,
                    locatedPhotoCount: records.count
                )
            )

            return records
        }.value
    }
}
