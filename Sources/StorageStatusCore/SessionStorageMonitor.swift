import Foundation

public struct StorageSessionSnapshot: Equatable, Sendable {
    public let overall: StorageSnapshot
    public let folders: [FolderUsage]

    public init(overall: StorageSnapshot, folders: [FolderUsage]) {
        self.overall = overall
        self.folders = folders
    }
}

public final class SessionStorageMonitor: @unchecked Sendable {
    private let storageMonitor: StorageMonitor
    private let directorySizer: any DirectorySizeCalculating
    private let fileManager: FileManager
    private let folderTargets: [FolderTarget]

    public convenience init() {
        let fileManager = FileManager.default
        self.init(
            storageMonitor: StorageMonitor(),
            directorySizer: FileManagerDirectorySizeCalculator(fileManager: fileManager),
            fileManager: fileManager,
            folderTargets: Self.defaultFolderTargets(fileManager: fileManager)
        )
    }

    public init(
        storageMonitor: StorageMonitor,
        directorySizer: any DirectorySizeCalculating,
        fileManager: FileManager = .default,
        folderTargets: [FolderTarget]
    ) {
        self.storageMonitor = storageMonitor
        self.directorySizer = directorySizer
        self.fileManager = fileManager
        self.folderTargets = folderTargets
    }

    public func currentSnapshot() throws -> StorageSessionSnapshot {
        let overall = try currentOverallSnapshot()
        let folders = currentFolderUsages()

        return StorageSessionSnapshot(overall: overall, folders: folders)
    }

    public func currentOverallSnapshot() throws -> StorageSnapshot {
        try storageMonitor.currentSnapshot()
    }

    public func currentFolderUsages() -> [FolderUsage] {
        let folders = folderTargets.compactMap { target -> FolderUsage? in
            guard fileManager.fileExists(atPath: target.url.path) else {
                return nil
            }

            let bytes = (try? directorySizer.sizeOfDirectory(at: target.url)) ?? 0
            return FolderUsage(target: target, bytes: bytes)
        }

        return folders
    }

    public static func defaultFolderTargets(fileManager: FileManager = .default) -> [FolderTarget] {
        let home = fileManager.homeDirectoryForCurrentUser
        return [
            FolderTarget(name: "Documents", url: home.appendingPathComponent("Documents")),
            FolderTarget(name: "Desktop", url: home.appendingPathComponent("Desktop"))
        ]
    }
}
