import Foundation
import Photos

/// Photos resolved from saved index records against the current photo library.
struct ResolvedPhotoIndex {
    let items: [PhotoAssetItem]
    let records: [PhotoIndexRecord]
}

protocol PhotoLibraryProviding: Sendable {
    typealias ScanProgressHandler = @Sendable (PhotoScanProgress) -> Void

    func currentAuthorizationStatus() -> PHAuthorizationStatus
    func requestAuthorization() async -> PHAuthorizationStatus
    func fetchLocationPhotos(limit: Int) async -> [PhotoAssetItem]
    func scanLocationPhotoIndex(progressHandler: @escaping ScanProgressHandler) async throws -> [PhotoIndexRecord]
    func resolveIndexRecords(_ records: [PhotoIndexRecord]) async -> ResolvedPhotoIndex
}

struct PhotoLibraryService: PhotoLibraryProviding {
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
        try await CancellableWork.run(priority: .userInitiated) {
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
        }
    }

    func resolveIndexRecords(_ records: [PhotoIndexRecord]) async -> ResolvedPhotoIndex {
        guard !records.isEmpty else { return ResolvedPhotoIndex(items: [], records: []) }

        return await Task.detached(priority: .userInitiated) {
            let identifiers = records.map(\.assetLocalIdentifier)
            // Only assets the app can currently access are returned (Limited access included).
            let assets = PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil)
            var assetByID: [String: PHAsset] = [:]
            var snapshots: [String: PhotoAssetSnapshot] = [:]
            assetByID.reserveCapacity(assets.count)
            snapshots.reserveCapacity(assets.count)

            assets.enumerateObjects { asset, _, _ in
                assetByID[asset.localIdentifier] = asset
                snapshots[asset.localIdentifier] = PhotoAssetSnapshot(
                    localIdentifier: asset.localIdentifier,
                    coordinate: asset.location?.coordinate,
                    creationDate: asset.creationDate
                )
            }

            let reconciledRecords = PhotoIndexReconciler.reconcile(records, with: snapshots)
            let items = reconciledRecords.compactMap { record in
                assetByID[record.assetLocalIdentifier].map { PhotoAssetItem(asset: $0) }
            }

            return ResolvedPhotoIndex(items: items, records: reconciledRecords)
        }.value
    }
}

enum CancellableWork {
    /// Runs `operation` off the caller's actor while forwarding the caller's cancellation to it.
    /// A plain `Task.detached { }.value` does not propagate cancellation to the detached task.
    static func run<T: Sendable>(
        priority: TaskPriority,
        operation: @escaping @Sendable () async throws -> T
    ) async throws -> T {
        let worker = Task.detached(priority: priority, operation: operation)
        return try await withTaskCancellationHandler {
            try await worker.value
        } onCancel: {
            worker.cancel()
        }
    }
}
