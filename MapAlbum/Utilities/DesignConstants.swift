import CoreLocation
import SwiftUI

enum DesignConstants {
    enum Map {
        static let maxAnnotations = 180
        static let maxAnnotationCount = maxAnnotations
        static let annotationThumbnailSize: CGFloat = 46
        static let annotationCornerRadius: CGFloat = 12
        static let annotationStrokeWidth: CGFloat = 2
        static let focusedAnnotationScale: CGFloat = 1.12
        static let focusLatitudeDelta: CLLocationDegrees = 0.01
        static let focusLongitudeDelta: CLLocationDegrees = 0.01
    }

    enum LocationButton {
        static let size: CGFloat = 46
        static let iconSize: CGFloat = 18
        static let trailingPadding: CGFloat = 16
        static let bottomOffsetAboveTray: CGFloat = 16
        static let labelSpacing: CGFloat = 8
        static let labelHorizontalPadding: CGFloat = 10
        static let labelVerticalPadding: CGFloat = 7
        static let labelCornerRadius: CGFloat = 14
        static let borderOpacity: CGFloat = 0.22
        static let borderWidth: CGFloat = 1
        static let shadowRadius: CGFloat = 8
        static let shadowYOffset: CGFloat = 3
        static let progressScale: CGFloat = 0.82
        static let showsLabel = true
    }

    enum Tray {
        static let thumbnailSize: CGFloat = 82
        static let thumbnailCornerRadius: CGFloat = 8
        static let horizontalPadding: CGFloat = 16
        static let itemSpacing: CGFloat = 12
        static let bottomPadding: CGFloat = 18
        static let height: CGFloat = 104
        static let emptyVerticalPadding: CGFloat = 24
        static let maxVisiblePhotos = 30
    }

    enum Performance {
        static let photoFetchLimit = 1_000
        static let mapUpdateCenterTolerance: CLLocationDegrees = 0.0008
        static let mapUpdateSpanToleranceRatio = 0.03
        static let thumbnailCacheCountLimit = 360
        static let thumbnailCacheTotalCostLimit = 24 * 1024 * 1024
    }

    enum Detail {
        static let contentPadding: CGFloat = 16
        static let contentSpacing: CGFloat = 18
        static let mapHeight: CGFloat = 180
        static let cornerRadius: CGFloat = 8
    }

    enum Surface {
        static let cornerRadius: CGFloat = 8
        static let statusHorizontalPadding: CGFloat = 16
        static let statusTopPadding: CGFloat = 12
        static let statusBottomPadding: CGFloat = 8
        static let statusEstimatedHeight: CGFloat = 40
        static let statusLimitedMessageExtraHeight: CGFloat = 18
    }
}
