import SwiftUI

struct MapPhotoAnnotationView: View, Equatable {
    let photo: PhotoAssetItem
    let isFocused: Bool
    let onTap: () -> Void

    static func == (lhs: MapPhotoAnnotationView, rhs: MapPhotoAnnotationView) -> Bool {
        lhs.photo.id == rhs.photo.id && lhs.isFocused == rhs.isFocused
    }

    var body: some View {
        PhotoThumbnailView(
            photo: photo,
            size: DesignConstants.Map.annotationThumbnailSize,
            cornerRadius: DesignConstants.Map.annotationCornerRadius
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignConstants.Map.annotationCornerRadius)
                .stroke(
                    isFocused ? .yellow : .white,
                    lineWidth: isFocused ? 3 : DesignConstants.Map.annotationStrokeWidth
                )
        }
        .scaleEffect(isFocused ? DesignConstants.Map.focusedAnnotationScale : 1)
        .shadow(radius: 3, y: 2)
        .onTapGesture(perform: onTap)
    }
}
