import SwiftUI

struct LaunchScreenView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: DesignConstants.Launch.contentSpacing) {
                Image("PicTrailLaunchLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: DesignConstants.Launch.iconSize,
                        height: DesignConstants.Launch.iconSize
                    )
                    .clipShape(RoundedRectangle(
                        cornerRadius: DesignConstants.Launch.iconCornerRadius,
                        style: .continuous
                    ))
                    .shadow(
                        color: Color.black.opacity(DesignConstants.Launch.iconShadowOpacity),
                        radius: DesignConstants.Launch.iconShadowRadius,
                        y: DesignConstants.Launch.iconShadowYOffset
                    )

                VStack(spacing: 6) {
                    Text("PicTavi")
                        .font(.title.bold())

                    // Own key: the onboarding heading uses the same Japanese text but a different English line.
                    Text(LocalizedStringResource("launch.tagline", defaultValue: "思い出を地図でふりかえる"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(32)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("PicTavi")
    }
}

#if DEBUG
struct LaunchScreenView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            LaunchScreenView()
                .previewDevice("iPhone SE (3rd generation)")
                .previewDisplayName("iPhone SE")

            LaunchScreenView()
                .previewDevice("iPhone 15")
                .previewDisplayName("iPhone")
        }
    }
}
#endif
