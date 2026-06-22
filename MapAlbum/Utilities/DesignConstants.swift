import CoreLocation
import SwiftUI

enum DesignConstants {
    enum Map {
        static let maxAnnotationCount = 500
        static let annotationThumbnailSize: CGFloat = 46
        static let annotationCornerRadius: CGFloat = 12
        static let annotationStrokeWidth: CGFloat = 2
        static let focusedAnnotationScale: CGFloat = 1.12
        static let focusLatitudeDelta: CLLocationDegrees = 0.01
        static let focusLongitudeDelta: CLLocationDegrees = 0.01
    }

    enum LocationButton {
        static let size: CGFloat = 46
        static let trailingPadding: CGFloat = 16
        static let bottomPadding: CGFloat = 14
        static let shadowRadius: CGFloat = 4
        static let shadowYOffset: CGFloat = 2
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
    }
}
