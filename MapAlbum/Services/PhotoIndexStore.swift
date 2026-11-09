import Foundation

/// Identifies the index state a writer observed. A write is accepted only if no other write,
/// invalidation, or deletion happened after the token was issued.
struct PhotoIndexWriteToken: Equatable, Sendable {
    let generation: Int
}

protocol PhotoIndexStoring: AnyObject, Sendable {
    func makeWriteToken() -> PhotoIndexWriteToken
    func loadRecords() async -> [PhotoIndexRecord]
    /// Returns `false` without writing when `token` is stale.
    @discardableResult
    func save(records: [PhotoIndexRecord], token: PhotoIndexWriteToken) async throws -> Bool
    func invalidatePendingWrites()
    func deleteIndex()
}

final class PhotoIndexStore: PhotoIndexStoring, @unchecked Sendable {
    private let fileManager: FileManager
    private let directoryURL: URL?
    private let fileName = "photo-location-index.json"
    private let lock = NSLock()
    private var writeGeneration = 0

    /// - Parameter directoryURL: Overrides the default `Application Support/MapAlbum` directory (tests).
    init(fileManager: FileManager = .default, directoryURL: URL? = nil) {
        self.fileManager = fileManager
        self.directoryURL = directoryURL
    }

    func makeWriteToken() -> PhotoIndexWriteToken {
        lock.withLock { PhotoIndexWriteToken(generation: writeGeneration) }
    }

    func invalidatePendingWrites() {
        lock.withLock { writeGeneration += 1 }
    }

    func deleteIndex() {
        lock.withLock {
            writeGeneration += 1

            do {
                let url = try indexURL()
                if fileManager.fileExists(atPath: url.path) {
                    try fileManager.removeItem(at: url)
                }
            } catch {
                PerformanceLogger.log("failed to delete photo index: \(error.localizedDescription)")
            }
        }
    }

    @discardableResult
    func save(records: [PhotoIndexRecord], token: PhotoIndexWriteToken) async throws -> Bool {
        try await Task.detached(priority: .utility) {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(records)
            return try self.write(data, token: token)
        }.value
    }

    func loadRecords() async -> [PhotoIndexRecord] {
        await Task.detached(priority: .utility) {
            do {
                let url = try self.indexURL()
                guard self.fileManager.fileExists(atPath: url.path) else { return [] }

                // Indexes written by 1.0 were included in device backups.
                try? Self.excludeFromBackup(url)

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

    func indexURL() throws -> URL {
        let directory = try directoryURL ?? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        .appendingPathComponent("MapAlbum", isDirectory: true)

        return directory.appendingPathComponent(fileName)
    }

    private func write(_ data: Data, token: PhotoIndexWriteToken) throws -> Bool {
        lock.lock()
        defer { lock.unlock() }

        guard token.generation == writeGeneration else { return false }

        let url = try indexURL()
        try fileManager.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        // The index can be rebuilt from the photo library, so keep it out of iCloud/computer backups.
        // An atomic write replaces the file, so the attribute is applied after every write.
        try Self.excludeFromBackup(url)
        writeGeneration += 1
        return true
    }

    private static func excludeFromBackup(_ url: URL) throws {
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var mutableURL = url
        try mutableURL.setResourceValues(values)
    }
}
