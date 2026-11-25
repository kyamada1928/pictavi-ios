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

        enum Cluster {
            static let minimumClusterCount = 2
            static let maxAnnotationItems = 180
            static let maxInputPhotos = 1_000
            static let zoomInPaddingMultiplier = 0.35
            static let minZoomLatitudeDelta: CLLocationDegrees = 0.006
            static let minZoomLongitudeDelta: CLLocationDegrees = 0.006

            static let gridScaleContinent: CLLocationDegrees = 10
            static let gridScaleCountry: CLLocationDegrees = 4
            static let gridScaleRegion: CLLocationDegrees = 1
            static let gridScaleCity: CLLocationDegrees = 0.18
            static let gridScaleArea: CLLocationDegrees = 0.045
            static let gridScaleStreet: CLLocationDegrees = 0.008

            static let thumbnailSize: CGFloat = 52
            static let cornerRadius: CGFloat = 12
            static let strokeWidth: CGFloat = 2
            static let stackOffset: CGFloat = 4
            static let stackRotationDegrees: Double = 5
            static let shadowRadius: CGFloat = 4
            static let shadowYOffset: CGFloat = 2
            static let badgeMinSize: CGFloat = 22
            static let badgeHorizontalPadding: CGFloat = 5
            static let badgeStrokeWidth: CGFloat = 2
            static let badgeOffset: CGFloat = 7
            static let badgeBackgroundColor = Color(red: 0.23, green: 0.55, blue: 0.58)
        }
    }

    enum LocationButton {
        static let size: CGFloat = 58
        static let iconSize: CGFloat = 25
        static let trailingPadding: CGFloat = 16
        static let bottomOffsetAboveTray: CGFloat = 16
        static let backgroundOpacity: CGFloat = 0.96
        static let innerAccentOpacity: CGFloat = 0.12
        static let borderOpacity: CGFloat = 0.55
        static let borderWidth: CGFloat = 2
        static let shadowRadius: CGFloat = 12
        static let shadowYOffset: CGFloat = 5
        static let progressScale: CGFloat = 0.9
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

    enum PhotoList {
        static let thumbnailSize: CGFloat = 96
        static let gridSpacing: CGFloat = 12
        static let horizontalPadding: CGFloat = 16
        static let verticalPadding: CGFloat = 16
        static let quickScrollThreshold = 30
        static let scrubberWidth: CGFloat = 18
        static let scrubberTrackWidth: CGFloat = 5
        static let scrubberThumbHeight: CGFloat = 44
        static let scrubberVerticalPadding: CGFloat = 26
        static let scrubberTrailingPadding: CGFloat = 6
        static let scrubberMinimumHeight: CGFloat = 160
        static let scrubberShadowRadius: CGFloat = 6
    }

    enum Launch {
        static let displayNanoseconds: UInt64 = 850_000_000
        static let contentSpacing: CGFloat = 18
        static let iconSize: CGFloat = 76
        static let iconCornerRadius: CGFloat = 20
        static let iconShadowOpacity: CGFloat = 0.16
        static let iconShadowRadius: CGFloat = 10
        static let iconShadowYOffset: CGFloat = 4
    }

    enum Performance {
        static let photoFetchLimit = 1_000
        static let fullScanProgressUpdateInterval = 500
        static let fullScanInitialRecordCapacity = 2_000
        static let mapUpdateCenterTolerance: CLLocationDegrees = 0.0008
        static let mapUpdateSpanToleranceRatio = 0.03
        static let thumbnailCacheCountLimit = 360
        static let thumbnailCacheTotalCostLimit = 24 * 1024 * 1024
    }

    enum LoadMode {
        static let cardCornerRadius: CGFloat = 8
    }

    enum ScanAd {
        /// How long the banner stays on screen before the completed scan screen can be closed.
        static let minimumDisplayDuration: TimeInterval = 5
        /// How long the completed screen waits for a banner that has not loaded yet before it can be closed anyway.
        static let maximumLoadWait: TimeInterval = 10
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

enum AppLinks {
    // Force unwrap is safe: the literal is a valid URL.
    static let privacyPolicy = URL(string: "https://kyamada1928.github.io/pictrail-legal/privacy.html")!
}
