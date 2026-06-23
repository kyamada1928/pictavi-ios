import Foundation
import Photos

struct PhotoLibraryService {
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
}
