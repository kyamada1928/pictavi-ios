import SwiftUI

enum DesignConstants {
    enum Map {
        static let maxAnnotationCount = 500
        static let annotationThumbnailSize: CGFloat = 46
        static let annotationCornerRadius: CGFloat = 12
        static let annotationStrokeWidth: CGFloat = 2
    }

    enum Tray {
        static let thumbnailSize: CGFloat = 82
        static let thumbnailCornerRadius: CGFloat = 8
        static let horizontalPadding: CGFloat = 16
        static let itemSpacing: CGFloat = 12
        static let bottomPadding: CGFloat = 18
        static let height: CGFloat = 104
        static let emptyVerticalPadding: CGFloat = 24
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
