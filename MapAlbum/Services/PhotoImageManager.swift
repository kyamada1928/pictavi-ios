import Photos
import UIKit

enum PhotoImageManager {
    static let shared = PHCachingImageManager()

    private static let thumbnailCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = DesignConstants.Performance.thumbnailCacheCountLimit
        cache.totalCostLimit = DesignConstants.Performance.thumbnailCacheTotalCostLimit
        return cache
    }()

    static func cachedThumbnail(for assetID: String, targetSize: CGSize) -> UIImage? {
        thumbnailCache.object(forKey: cacheKey(assetID: assetID, targetSize: targetSize))
    }

    @discardableResult
    static func requestThumbnail(
        for asset: PHAsset,
        targetSize: CGSize,
        contentMode: PHImageContentMode = .aspectFill,
        completion: @escaping (UIImage?) -> Void
    ) -> PHImageRequestID {
        if let image = cachedThumbnail(for: asset.localIdentifier, targetSize: targetSize) {
            completion(image)
            return PHInvalidImageRequestID
        }

        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = false
        options.isSynchronous = false

        #if DEBUG
        PerformanceLogger.log("thumbnail request asset=\(asset.localIdentifier) size=\(Int(targetSize.width))x\(Int(targetSize.height))")
        #endif

        return shared.requestImage(
            for: asset,
            targetSize: targetSize,
            contentMode: contentMode,
            options: options
        ) { result, info in
            guard let result else {
                completion(nil)
                return
            }

            let isDegraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false
            if !isDegraded {
                let cost = max(Int(result.size.width * result.size.height * result.scale * result.scale * 4), 1)
                thumbnailCache.setObject(
                    result,
                    forKey: cacheKey(assetID: asset.localIdentifier, targetSize: targetSize),
                    cost: cost
                )
            }

            completion(result)
        }
    }

    /// Drops in-memory thumbnails, e.g. after photo access was revoked.
    static func purgeCaches() {
        thumbnailCache.removeAllObjects()
        shared.stopCachingImagesForAllAssets()
    }

    static func cancelImageRequest(_ requestID: PHImageRequestID?) {
        guard let requestID, requestID != PHInvalidImageRequestID else { return }
        shared.cancelImageRequest(requestID)
    }

    private static func cacheKey(assetID: String, targetSize: CGSize) -> NSString {
        "\(assetID)|\(Int(targetSize.width.rounded()))x\(Int(targetSize.height.rounded()))" as NSString
    }
}
