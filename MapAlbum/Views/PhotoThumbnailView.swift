import Photos
import SwiftUI
import UIKit

struct PhotoThumbnailView: View {
    let photo: PhotoAssetItem
    let size: CGFloat
    let cornerRadius: CGFloat

    @State private var image: UIImage?
    @State private var requestID: PHImageRequestID?

    private let imageManager = PhotoImageManager.shared

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else if photo.asset == nil {
                MockThumbnailView(photo: photo)
            } else {
                ZStack {
                    Rectangle()
                        .fill(.secondary.opacity(0.18))
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .contentShape(RoundedRectangle(cornerRadius: cornerRadius))
        .task(id: photo.id) {
            requestThumbnail()
        }
        .onDisappear {
            if let requestID {
                imageManager.cancelImageRequest(requestID)
            }
        }
    }

    private func requestThumbnail() {
        guard let asset = photo.asset else { return }

        if let requestID {
            imageManager.cancelImageRequest(requestID)
        }

        let scale = UIScreen.main.scale
        let targetSize = CGSize(width: size * scale, height: size * scale)
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true

        requestID = imageManager.requestImage(
            for: asset,
            targetSize: targetSize,
            contentMode: .aspectFill,
            options: options
        ) { result, _ in
            guard let result else { return }
            Task { @MainActor in
                image = result
            }
        }
    }
}

private struct MockThumbnailView: View {
    let photo: PhotoAssetItem

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hue: photo.mockHue, saturation: 0.62, brightness: 0.92),
                    Color(hue: shiftedHue, saturation: 0.48, brightness: 0.58)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: symbolName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    private var shiftedHue: Double {
        let value = photo.mockHue + 0.12
        return value > 1 ? value - 1 : value
    }

    private var symbolName: String {
        guard let title = photo.mockTitle else { return "photo" }
        if title.contains("Castle") || title.contains("Kyoto") { return "building.columns.fill" }
        if title.contains("Tower") || title.contains("Tokyo") { return "building.2.fill" }
        if title.contains("Singapore") || title.contains("Paris") { return "airplane" }
        return "photo.fill"
    }
}
