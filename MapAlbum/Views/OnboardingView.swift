import Photos
import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            VStack(spacing: 12) {
                Text("MemoryMap")
                    .font(.largeTitle.bold())

                Text("地図で開く、あなたの写真フォルダ。")
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 14) {
                InfoRow(text: "写真に保存されている撮影場所を使って、写真を地図上に表示します。")
                InfoRow(text: "写真や位置情報は端末内で処理され、サーバーには送信しません。")
                InfoRow(text: "現在地は取得しません。")
                InfoRow(text: "利用には写真ライブラリへのアクセス許可が必要です。")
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
                Text(viewModel.authorizationState == .denied || viewModel.authorizationState == .restricted ? "設定を開く" : "写真へのアクセスを許可する")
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
    let text: String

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
