import Photos
import XCTest
@testable import MapAlbum

/// The Limited picker API is a PhotosUI category on PHPhotoLibrary. It exists at runtime only if the app
/// links PhotosUI; without it, 「選択を変更」 crashed with an unrecognized selector on iOS 27.
/// This file must not import PhotosUI, so it checks what the app binary itself loads.
final class PhotoLibraryLinkageTests: XCTestCase {
    func testLimitedLibraryPickerIsAvailableAtRuntime() {
        let selector = NSSelectorFromString("presentLimitedLibraryPickerFromViewController:completionHandler:")

        XCTAssertTrue(PHPhotoLibrary.instancesRespond(to: selector))
    }
}
