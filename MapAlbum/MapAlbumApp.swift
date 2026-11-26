import SwiftUI
import Photos

@main
struct MapAlbumApp: App {
    @StateObject private var viewModel = PhotoMapViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            AppEntryView()
                .environmentObject(viewModel)
                .task {
                    await viewModel.refreshAuthorizationStatus()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            Task {
                await viewModel.handleScenePhaseChange(phase)
            }
        }
    }
}

private struct AppEntryView: View {
    @State private var isShowingLaunchScreen = true

    var body: some View {
        ZStack {
            RootView()

            if isShowingLaunchScreen {
                LaunchScreenView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: DesignConstants.Launch.displayNanoseconds)
            withAnimation(.easeOut(duration: 0.24)) {
                isShowingLaunchScreen = false
            }
        }
    }
}

private struct RootView: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel
    #if DEBUG
    @State private var isShowingUIDebugMenu = false
    #endif

    var body: some View {
        Group {
            switch viewModel.authorizationState {
            case .authorized:
                MainTabView()
            case .notDetermined, .denied, .restricted:
                OnboardingView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .sheet(
            isPresented: Binding(
                get: { viewModel.isFullScanInProgress || viewModel.isShowingFullScanResult },
                set: { isPresented in
                    guard !isPresented else { return }
                    if viewModel.isFullScanInProgress {
                        viewModel.cancelFullScan()
                    } else {
                        viewModel.dismissFullScanResult()
                    }
                }
            )
        ) {
            FullScanProgressView(
                progress: viewModel.scanProgress,
                isCompleted: viewModel.isShowingFullScanResult,
                onCancel: { viewModel.cancelFullScan() },
                onDone: { viewModel.dismissFullScanResult() }
            )
            // Each scan start (the sheet appears once per scan); the banner then outlives the sheet.
            .onAppear { ScanBannerAd.shared.beginScanSession() }
            .interactiveDismissDisabled(!viewModel.isShowingFullScanResult)
        }
        #if DEBUG
        .overlay(alignment: .topTrailing) {
            Button {
                isShowingUIDebugMenu = true
            } label: {
                Image(systemName: "rectangle.3.group.bubble.left")
                    .font(.headline)
                    .frame(width: 42, height: 42)
                    .background(.regularMaterial)
                    .clipShape(Circle())
                    .shadow(radius: 4, y: 2)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .padding(.trailing, 12)
        }
        .sheet(isPresented: $isShowingUIDebugMenu) {
            UIDebugMenuView()
        }
        #endif
    }
}

private struct MainTabView: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel
    @State private var selectedTab: MainTab = .map

    var body: some View {
        TabView(selection: $selectedTab) {
            MapScreen()
                .tabItem {
                    Label("地図", systemImage: "map")
                }
                .tag(MainTab.map)

            PhotoListView { photo in
                viewModel.focus(on: photo)
                selectedTab = .map
            }
            .tabItem {
                Label("写真一覧", systemImage: "photo.on.rectangle")
            }
            .tag(MainTab.photoList)

            PhotoLoadModeSettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
                .tag(MainTab.settings)
        }
    }
}

private enum MainTab: Hashable {
    case map
    case photoList
    case settings
}
