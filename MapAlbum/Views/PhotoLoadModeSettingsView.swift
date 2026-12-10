import Photos
import SwiftUI

struct PhotoLoadModeSettingsView: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel
    @State private var showsAdPrivacyOptions = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ModeOptionView(
                        title: "高速モード",
                        subtitle: "最近の位置情報つき写真1000枚を表示します。すぐに使い始めたい方におすすめです。",
                        systemImage: "bolt.fill",
                        isSelected: viewModel.loadMode == .quick1000
                    ) {
                        viewModel.setLoadMode(.quick1000)
                    }

                    ModeOptionView(
                        title: "全件スキャン",
                        subtitle: "写真ライブラリ全体を端末内でスキャンします。過去の旅行や昔の写真も地図に表示できます。",
                        systemImage: "map.fill",
                        isSelected: viewModel.loadMode == .fullScan
                    ) {
                        viewModel.setLoadMode(.fullScan)
                    }
                } header: {
                    Text("表示モード")
                } footer: {
                    Text("OSの写真アクセス許可とは別の、PicTavi内の読み込み設定です。写真本体は保存しません。")
                }

                if viewModel.authorizationStatus == .limited {
                    Section("写真アクセス") {
                        Text("現在選択されている写真だけを表示しています。表示対象を増やすには、写真の選択を変更してください。")
                            .font(.callout)
                            .foregroundStyle(.secondary)

                        Button("選択写真を変更") {
                            viewModel.openLimitedPhotoPicker()
                        }
                    }
                }

                Section("現在の状態") {
                    LabeledContent("読み込みモード", value: viewModel.loadMode.title)
                    LabeledContent("位置情報つき写真", value: String(localized: "\(viewModel.photos.count.formatted())枚"))

                    if viewModel.didLoadFromIndexCache {
                        LabeledContent("表示元", value: String(localized: "保存済みインデックス"))
                    }
                }

                Section {
                    // iOS keeps the per-app language in the Settings app; PicTrail follows it.
                    Button {
                        viewModel.openAppSettings()
                    } label: {
                        LabeledContent("表示言語", value: currentLanguageName)
                    }
                } header: {
                    Text("言語")
                } footer: {
                    Text("表示言語はiOSの設定アプリで変更できます。")
                }

                Section {
                    Link("プライバシーポリシー", destination: AppLinks.privacyPolicy)

                    // Only where ad consent applies (for example the EEA, the UK or Switzerland).
                    if showsAdPrivacyOptions {
                        Button("広告のプライバシー設定") {
                            AdsConfiguration.presentPrivacyOptions()
                        }
                    }
                } header: {
                    Text("プライバシー")
                } footer: {
                    if showsAdPrivacyOptions {
                        Text("全件スキャン画面の広告について、同意した内容を変更できます。")
                    }
                }
            }
            .navigationTitle("設定")
            .onAppear {
                showsAdPrivacyOptions = AdsConfiguration.isPrivacyOptionsEntryRequired
            }
        }
    }

    private var currentLanguageName: String {
        let code = Bundle.main.preferredLocalizations.first ?? "en"
        return Locale.current.localizedString(forLanguageCode: code) ?? code
    }
}

private struct ModeOptionView: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let systemImage: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: systemImage)
                    .foregroundStyle(isSelected ? Color.white : Color.accentColor)
                    .frame(width: 32, height: 32)
                    .background(isSelected ? Color.accentColor : Color.accentColor.opacity(0.12))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.accentColor)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
struct PhotoLoadModeSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        PhotoLoadModeSettingsView()
            .environmentObject(MockPhotoDataFactory.viewModel())
    }
}
#endif
