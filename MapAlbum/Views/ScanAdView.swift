import SwiftUI

struct ScanAdView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("広告")
                .font(.caption)
                .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 12)
                .fill(.secondary.opacity(0.12))
                .frame(height: DesignConstants.LoadMode.scanAdHeight)
                .overlay {
                    Text("ここに広告が表示されます")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
        }
    }
}

#if DEBUG
struct ScanAdView_Previews: PreviewProvider {
    static var previews: some View {
        ScanAdView()
            .padding()
            .previewLayout(.sizeThatFits)
    }
}
#endif
