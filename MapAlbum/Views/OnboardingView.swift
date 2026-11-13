import Photos
import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            VStack(spacing: 12) {
                Text("PicTrail")
                    .font(.largeTitle.bold())

                Text("地図で開く、あなたの写真フォルダ。")
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 14) {
                InfoRow(text: "PicTrailでは、撮影場所付き写真を地図上に表示するために写真ライブラリを使用します。")
                InfoRow(text: "写真本体は保存・アップロードされません。")
                InfoRow(text: "次の画面で、PicTrailがアクセスできる写真の範囲を選択できます。")
                InfoRow(text: "現在地は、地図を現在地付近へ移動するために使用し、サーバーには送信しません。")
            }
            .padding(20)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            if viewModel.authorizationState == .denied || viewModel.authorizationState == .restricted {
                Text("写真へのアクセスが許可されていません。設定アプリで写真アクセスを許可してください。")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                if viewModel.authorizationState == .denied || viewModel.authorizationState == .restricted {
                    viewModel.openAppSettings()
                } else {
                    Task {
                        await viewModel.requestPhotoAccess()
                    }
                }
            } label: {
                Text(viewModel.authorizationState == .denied || viewModel.authorizationState == .restricted ? LocalizedStringKey("設定を開く") : LocalizedStringKey("続ける"))
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isLoading)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

private struct InfoRow: View {
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .imageScale(.medium)
            Text(text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#if DEBUG
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            OnboardingView()
                .environmentObject(PhotoMapViewModel())
                .previewDevice("iPhone SE (3rd generation)")
                .previewDisplayName("iPhone SE")

            OnboardingView()
                .environmentObject(PhotoMapViewModel())
                .previewDevice("iPhone 15")
                .previewDisplayName("iPhone")

            OnboardingView()
                .environmentObject(PhotoMapViewModel())
                .previewDevice("iPhone 15 Pro Max")
                .previewDisplayName("Pro Max")
        }
    }
}
#endif
