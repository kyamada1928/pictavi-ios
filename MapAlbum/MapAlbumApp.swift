import SwiftUI
import Photos

@main
struct MapAlbumApp: App {
    @StateObject private var viewModel = PhotoMapViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(viewModel)
                .task {
                    await viewModel.refreshAuthorizationStatus()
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
                MapScreen()
            case .notDetermined, .denied, .restricted:
                OnboardingView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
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
