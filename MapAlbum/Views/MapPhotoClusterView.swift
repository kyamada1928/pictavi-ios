import SwiftUI

struct MapPhotoClusterView: View, Equatable {
    let cluster: PhotoCluster
    let isFocused: Bool
    let onTap: () -> Void

    static func == (lhs: MapPhotoClusterView, rhs: MapPhotoClusterView) -> Bool {
        lhs.cluster.id == rhs.cluster.id && lhs.isFocused == rhs.isFocused
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                RoundedRectangle(cornerRadius: DesignConstants.Map.Cluster.cornerRadius)
                    .fill(.white.opacity(0.88))
                    .frame(
                        width: DesignConstants.Map.Cluster.thumbnailSize,
                        height: DesignConstants.Map.Cluster.thumbnailSize
                    )
                    .rotationEffect(.degrees(-DesignConstants.Map.Cluster.stackRotationDegrees))
                    .offset(
                        x: -DesignConstants.Map.Cluster.stackOffset,
                        y: DesignConstants.Map.Cluster.stackOffset
                    )

                RoundedRectangle(cornerRadius: DesignConstants.Map.Cluster.cornerRadius)
                    .fill(.white.opacity(0.94))
                    .frame(
                        width: DesignConstants.Map.Cluster.thumbnailSize,
                        height: DesignConstants.Map.Cluster.thumbnailSize
                    )
                    .rotationEffect(.degrees(DesignConstants.Map.Cluster.stackRotationDegrees))
                    .offset(
                        x: DesignConstants.Map.Cluster.stackOffset,
                        y: -DesignConstants.Map.Cluster.stackOffset
                    )

                PhotoThumbnailView(
                    photo: cluster.representativePhoto,
                    size: DesignConstants.Map.Cluster.thumbnailSize,
                    cornerRadius: DesignConstants.Map.Cluster.cornerRadius
                )
                .overlay {
                    RoundedRectangle(cornerRadius: DesignConstants.Map.Cluster.cornerRadius)
                        .stroke(
                            isFocused ? .yellow : .white,
                            lineWidth: isFocused ? 3 : DesignConstants.Map.Cluster.strokeWidth
                        )
                }
            }
            .scaleEffect(isFocused ? DesignConstants.Map.focusedAnnotationScale : 1)
            .shadow(
                radius: DesignConstants.Map.Cluster.shadowRadius,
                y: DesignConstants.Map.Cluster.shadowYOffset
            )

            Text("\(cluster.count)")
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(
                    minWidth: DesignConstants.Map.Cluster.badgeMinSize,
                    minHeight: DesignConstants.Map.Cluster.badgeMinSize
                )
                .padding(.horizontal, DesignConstants.Map.Cluster.badgeHorizontalPadding)
                .background(DesignConstants.Map.Cluster.badgeBackgroundColor)
                .clipShape(Capsule())
                .overlay {
                    Capsule()
                        .stroke(.white, lineWidth: DesignConstants.Map.Cluster.badgeStrokeWidth)
                }
                .offset(
                    x: DesignConstants.Map.Cluster.badgeOffset,
                    y: -DesignConstants.Map.Cluster.badgeOffset
                )
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityLabel("\(cluster.count)枚の写真")
        .accessibilityHint("タップするとこの写真群にズームします")
    }
}

#if DEBUG
struct MapPhotoClusterView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color(.systemTeal)
                .opacity(0.24)
                .ignoresSafeArea()
            MapPhotoClusterView(
                cluster: PhotoCluster(
                    id: "preview-cluster",
                    photos: Array(MockPhotoDataFactory.annotationStress.prefix(24))
                ),
                isFocused: false
            ) {}
        }
        .previewLayout(.sizeThatFits)
        .padding(32)
        .previewDisplayName("Photo Cluster")
    }
}
#endif
