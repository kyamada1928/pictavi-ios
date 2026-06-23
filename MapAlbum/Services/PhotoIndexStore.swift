import Foundation
import Photos

struct PhotoIndexStore {
    private let fileManager: FileManager
    private let fileName = "photo-location-index.json"

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    func save(records: [PhotoIndexRecord]) async throws {
        try await Task.detached(priority: .utility) {
            let url = try indexURL()
            try fileManager.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )

            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(records)
            try data.write(to: url, options: [.atomic])
        }.value
    }

    func loadRecords() async -> [PhotoIndexRecord] {
        await Task.detached(priority: .utility) {
            do {
                let url = try indexURL()
                guard fileManager.fileExists(atPath: url.path) else { return [] }

                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                return try decoder.decode([PhotoIndexRecord].self, from: data)
            } catch {
                PerformanceLogger.log("failed to load photo index: \(error.localizedDescription)")
                return []
            }
        }.value
    }

    func loadPhotoItems() async -> [PhotoAssetItem] {
        let records = await loadRecords()
        guard !records.isEmpty else { return [] }

        return await Task.detached(priority: .userInitiated) {
            let identifiers = records.map(\.assetLocalIdentifier)
            let assets = PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil)
            var assetByID: [String: PHAsset] = [:]
            assetByID.reserveCapacity(assets.count)

            assets.enumerateObjects { asset, _, _ in
                assetByID[asset.localIdentifier] = asset
            }

            return records.compactMap { record in
                guard let asset = assetByID[record.assetLocalIdentifier] else { return nil }
                return PhotoAssetItem(indexRecord: record, asset: asset)
            }
        }.value
    }

    private func indexURL() throws -> URL {
        let directory = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        return directory
            .appendingPathComponent("MapAlbum", isDirectory: true)
            .appendingPathComponent(fileName)
    }
}
