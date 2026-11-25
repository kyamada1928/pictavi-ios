import SwiftUI

struct FullScanProgressView: View {
    let progress: PhotoScanProgress
    var isCompleted = false
    let onCancel: () -> Void
    var onDone: () -> Void = {}

    @State private var adStatus: ScanAdStatus = AdsConfiguration.fullScanBannerAdUnitID == nil ? .unavailable : .loading
    @State private var adDisplayedAt: Date?
    @State private var completedAt: Date?
    @State private var isCloseUnlocked = false

    private var closeUnlockDate: Date? {
        guard let completedAt else { return nil }
        return ScanResultCloseGate.unlockDate(completedAt: completedAt, adDisplayedAt: adDisplayedAt, adStatus: adStatus)
    }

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
                ScanAdView(status: $adStatus)

                Spacer()

                if isCompleted {
                    Button(action: onDone) {
                        doneButtonLabel
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!isCloseUnlocked)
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
        // During the scan a swipe would cancel it; after it, closing waits like the button.
        .interactiveDismissDisabled(!(isCompleted && isCloseUnlocked))
        .onAppear {
            if isCompleted, completedAt == nil {
                completedAt = Date()
            }
        }
        .onChange(of: isCompleted) { _, completed in
            if completed, completedAt == nil {
                completedAt = Date()
            }
        }
        .onChange(of: adStatus) { _, status in
            if status == .displayed, adDisplayedAt == nil {
                adDisplayedAt = Date()
            }
        }
        .task(id: closeUnlockDate) {
            guard let closeUnlockDate, !isCloseUnlocked else { return }
            let wait = closeUnlockDate.timeIntervalSinceNow
            if wait > 0 {
                try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
                guard !Task.isCancelled else { return }
            }
            isCloseUnlocked = true
        }
    }

    @ViewBuilder
    private var doneButtonLabel: some View {
        if isCloseUnlocked || adStatus != .displayed {
            Text("地図を見る")
        } else if let closeUnlockDate {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let seconds = max(1, Int(closeUnlockDate.timeIntervalSince(context.date).rounded(.up)))
                Text("地図を見る（\(seconds)）")
            }
        } else {
            Text("地図を見る")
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
