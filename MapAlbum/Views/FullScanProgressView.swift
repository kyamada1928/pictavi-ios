import SwiftUI

struct FullScanProgressView: View {
    let progress: PhotoScanProgress
    var isCompleted = false
    let onCancel: () -> Void
    var onDone: () -> Void = {}

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isCompleted ? "スキャンが完了しました" : "写真ライブラリをスキャン中")
                        .font(.title2.bold())

                    Text("写真は端末内で処理され、アップロードされません。地図表示に必要なメタデータだけを保存します。")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: 10) {
                    ProgressView(value: progress.progress)
                        .progressViewStyle(.linear)

                    if isCompleted {
                        Text("\(progress.totalCount.formatted())枚を確認しました")
                            .font(.subheadline.weight(.semibold))
                    } else {
                        Text("\(progress.totalCount.formatted())枚中 \(progress.scannedCount.formatted())枚を確認中")
                            .font(.subheadline.weight(.semibold))
                    }

                    Text("位置情報つき写真 \(progress.locatedPhotoCount.formatted())枚を検出")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: DesignConstants.LoadMode.cardCornerRadius))

                // Stays in place when the scan completes, so a banner still loading keeps loading.
                ScanAdView()

                Spacer()

                if isCompleted {
                    Button(action: onDone) {
                        Text("地図を見る")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button(role: .cancel, action: onCancel) {
                        Text("キャンセル")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(20)
            .navigationTitle("全件スキャン")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#if DEBUG
struct FullScanProgressView_Previews: PreviewProvider {
    static var previews: some View {
        FullScanProgressView(
            progress: PhotoScanProgress(
                scannedCount: 4_200,
                totalCount: 12_430,
                locatedPhotoCount: 1_230
            ),
            onCancel: {}
        )
        FullScanProgressView(
            progress: PhotoScanProgress(
                scannedCount: 12_430,
                totalCount: 12_430,
                locatedPhotoCount: 3_210
            ),
            isCompleted: true,
            onCancel: {}
        )
    }
}
#endif
