import SwiftUI

struct LaunchScreenView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: DesignConstants.Launch.contentSpacing) {
                ZStack {
                    RoundedRectangle(cornerRadius: DesignConstants.Launch.iconCornerRadius)
                        .fill(Color.accentColor.opacity(DesignConstants.Launch.iconBackgroundOpacity))
                        .frame(
                            width: DesignConstants.Launch.iconSize,
                            height: DesignConstants.Launch.iconSize
                        )

                    Image(systemName: "map.fill")
                        .font(.system(size: DesignConstants.Launch.symbolSize, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                }

                VStack(spacing: 6) {
                    Text("MemoryMap")
                        .font(.title.bold())

                    Text("地図で開く、あなたの写真フォルダ。")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(32)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("MemoryMap")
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
