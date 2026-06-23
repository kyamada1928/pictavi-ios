import SwiftUI

struct CurrentLocationButtonView: View {
    let isLoading: Bool
    let bottomPanelHeight: CGFloat
    let action: () -> Void

    var body: some View {
        VStack {
            Spacer()

            HStack {
                Spacer()

                HStack(spacing: DesignConstants.LocationButton.labelSpacing) {
                    if DesignConstants.LocationButton.showsLabel {
                        Text("現在地")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.primary)
                            .padding(.horizontal, DesignConstants.LocationButton.labelHorizontalPadding)
                            .padding(.vertical, DesignConstants.LocationButton.labelVerticalPadding)
                            .background(.regularMaterial)
                            .clipShape(Capsule())
                            .overlay {
                                Capsule()
                                    .stroke(
                                        .primary.opacity(DesignConstants.LocationButton.borderOpacity),
                                        lineWidth: DesignConstants.LocationButton.borderWidth
                                    )
                            }
                            .shadow(
                                radius: DesignConstants.LocationButton.shadowRadius,
                                y: DesignConstants.LocationButton.shadowYOffset
                            )
                    }

                    Button(action: action) {
                        ZStack {
                            Circle()
                                .fill(.regularMaterial)

                            Circle()
                                .stroke(
                                    .primary.opacity(DesignConstants.LocationButton.borderOpacity),
                                    lineWidth: DesignConstants.LocationButton.borderWidth
                                )

                            if isLoading {
                                ProgressView()
                                    .controlSize(.small)
                                    .scaleEffect(DesignConstants.LocationButton.progressScale)
                            } else {
                                Image(systemName: "location.fill")
                                    .font(.system(size: DesignConstants.LocationButton.iconSize, weight: .semibold))
                                    .foregroundStyle(.primary)
                            }
                        }
                        .frame(
                            width: DesignConstants.LocationButton.size,
                            height: DesignConstants.LocationButton.size
                        )
                        .shadow(
                            radius: DesignConstants.LocationButton.shadowRadius,
                            y: DesignConstants.LocationButton.shadowYOffset
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(isLoading)
                    .accessibilityLabel("現在地へ移動")
                    .accessibilityHint("現在地を取得して地図を移動します")
                }
                .padding(.trailing, DesignConstants.LocationButton.trailingPadding)
                .padding(.bottom, bottomPadding)
            }
        }
        .allowsHitTesting(true)
    }

    private var bottomPadding: CGFloat {
        bottomPanelHeight + DesignConstants.LocationButton.bottomOffsetAboveTray
    }
}

#if DEBUG
struct CurrentLocationButtonView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ZStack {
                Color(.systemTeal)
                    .opacity(0.25)
                    .ignoresSafeArea()
                CurrentLocationButtonView(
                    isLoading: false,
                    bottomPanelHeight: DesignConstants.Tray.height + DesignConstants.Surface.statusEstimatedHeight
                ) {}
            }
            .previewDisplayName("通常")

            ZStack {
                Color(.systemTeal)
                    .opacity(0.25)
                    .ignoresSafeArea()
                CurrentLocationButtonView(
                    isLoading: true,
                    bottomPanelHeight: DesignConstants.Tray.height + DesignConstants.Surface.statusEstimatedHeight
                ) {}
            }
            .previewDisplayName("取得中")
        }
        .previewDevice("iPhone 15")
    }
}
#endif
