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

                Button(action: action) {
                    ZStack {
                        Circle()
                            .fill(Color(.systemBackground).opacity(DesignConstants.LocationButton.backgroundOpacity))

                        Circle()
                            .fill(Color.accentColor.opacity(DesignConstants.LocationButton.innerAccentOpacity))
                            .padding(6)

                        Circle()
                            .stroke(
                                Color.accentColor.opacity(DesignConstants.LocationButton.borderOpacity),
                                lineWidth: DesignConstants.LocationButton.borderWidth
                            )

                        if isLoading {
                            ProgressView()
                                .controlSize(.small)
                                .scaleEffect(DesignConstants.LocationButton.progressScale)
                        } else {
                            Image(systemName: "location.fill")
                                .font(.system(size: DesignConstants.LocationButton.iconSize, weight: .bold))
                                .foregroundStyle(Color.accentColor)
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
