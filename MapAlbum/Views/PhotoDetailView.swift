import MapKit
import Photos
import SwiftUI

struct PhotoDetailView: View {
    let photo: PhotoAssetItem

    @State private var image: UIImage?
    @State private var requestID: PHImageRequestID?
    @State private var mapPosition: MapCameraPosition

    private let imageManager = PhotoImageManager.shared

    init(photo: PhotoAssetItem) {
        self.photo = photo
        let region = MKCoordinateRegion(
            center: photo.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
        _mapPosition = State(initialValue: .region(region))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignConstants.Detail.contentSpacing) {
                imageView

                VStack(alignment: .leading, spacing: 10) {
                    DetailRow(title: "撮影日時", value: formattedDate)
                    DetailRow(title: "緯度", value: String(format: "%.6f", photo.coordinate.latitude))
                    DetailRow(title: "経度", value: String(format: "%.6f", photo.coordinate.longitude))
                }
                .font(.body)

                Map(position: $mapPosition) {
                    Marker("撮影場所", coordinate: photo.coordinate)
                }
                .frame(height: DesignConstants.Detail.mapHeight)
                .clipShape(RoundedRectangle(cornerRadius: DesignConstants.Detail.cornerRadius))
            }
            .padding(DesignConstants.Detail.contentPadding)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .navigationTitle("写真詳細")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: photo.id) {
            requestFullImage()
        }
        .onDisappear {
            if let requestID {
                imageManager.cancelImageRequest(requestID)
            }
        }
    }

    private var imageView: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else if photo.asset == nil {
                MockDetailImage(photo: photo)
            } else {
                ZStack {
                    Rectangle()
                        .fill(.secondary.opacity(0.16))
                    ProgressView()
                }
                .aspectRatio(1, contentMode: .fit)
            }
        }
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: DesignConstants.Detail.cornerRadius))
    }

    private var formattedDate: String {
        guard let creationDate = photo.creationDate else {
            return String(localized: "不明")
        }

        return creationDate.formatted(date: .abbreviated, time: .shortened)
    }

    private func requestFullImage() {
        guard let asset = photo.asset else { return }

        if let requestID {
            imageManager.cancelImageRequest(requestID)
        }

        let targetWidth = UIScreen.main.bounds.width * UIScreen.main.scale
        let targetSize = CGSize(width: targetWidth, height: targetWidth)
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true

        requestID = imageManager.requestImage(
            for: asset,
            targetSize: targetSize,
            contentMode: .aspectFit,
            options: options
        ) { result, _ in
            guard let result else { return }
            Task { @MainActor in
                image = result
            }
        }
    }
}

private struct MockDetailImage: View {
    let photo: PhotoAssetItem

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [
                    Color(hue: photo.mockHue, saturation: 0.58, brightness: 0.94),
                    Color(hue: shiftedHue, saturation: 0.55, brightness: 0.52)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "photo.fill")
                    .font(.system(size: 42, weight: .bold))
                Text(photo.mockTitle ?? "Mock Photo")
                    .font(.title2.bold())
            }
            .foregroundStyle(.white)
            .padding(20)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var shiftedHue: Double {
        let value = photo.mockHue + 0.12
        return value > 1 ? value - 1 : value
    }
}

private struct DetailRow: View {
    let title: LocalizedStringKey
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}

#if DEBUG
struct PhotoDetailView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                PhotoDetailView(photo: MockPhotoDataFactory.detailPhoto)
            }
            .previewDevice("iPhone SE (3rd generation)")
            .previewDisplayName("iPhone SE")

            NavigationStack {
                PhotoDetailView(photo: MockPhotoDataFactory.detailPhoto)
            }
            .previewDevice("iPhone 15")
            .previewDisplayName("iPhone")

            NavigationStack {
                PhotoDetailView(photo: MockPhotoDataFactory.detailPhoto)
            }
            .previewDevice("iPhone 15 Pro Max")
            .previewDisplayName("Pro Max")
        }
    }
}
#endif
