import Foundation
import Testing

@testable import StorageStatusCore

struct SessionStorageMonitorTests {
    @Test func includesExistingFolderUsage() throws {
        let target = FolderTarget(name: "Documents", url: URL(fileURLWithPath: "/"))
        let monitor = SessionStorageMonitor(
            storageMonitor: StorageMonitor(
                loader: StubCapacityLoader(
                    values: VolumeCapacityValues(
                        importantAvailableBytes: 25,
                        availableBytes: 20,
                        totalBytes: 100
                    )
                )
            ),
            directorySizer: StubDirectorySizer(bytes: 12),
            folderTargets: [target]
        )

        let snapshot = try monitor.currentSnapshot()

        #expect(snapshot.overall == StorageSnapshot(availableBytes: 20, totalBytes: 100))
        #expect(snapshot.folders == [FolderUsage(target: target, bytes: 12)])
    }

    @Test func skipsMissingFolders() throws {
        let missingTarget = FolderTarget(
            name: "Missing",
            url: URL(fileURLWithPath: "/this/path/should/not/exist")
        )
        let monitor = SessionStorageMonitor(
            storageMonitor: StorageMonitor(
                loader: StubCapacityLoader(
                    values: VolumeCapacityValues(
                        importantAvailableBytes: 25,
                        availableBytes: 20,
                        totalBytes: 100
                    )
                )
            ),
            directorySizer: StubDirectorySizer(bytes: 12),
            folderTargets: [missingTarget]
        )

        let snapshot = try monitor.currentSnapshot()

        #expect(snapshot.folders.isEmpty)
    }

    @Test func defaultTargetsAreDocumentsAndDesktopOnly() {
        let targets = SessionStorageMonitor.defaultFolderTargets()

        #expect(targets.map(\.name) == ["Documents", "Desktop"])
    }
}

private struct StubCapacityLoader: VolumeCapacityLoading {
    let values: VolumeCapacityValues

    func capacityValues(for volumeURL: URL) throws -> VolumeCapacityValues {
        values
    }
}

private struct StubDirectorySizer: DirectorySizeCalculating {
    let bytes: Int64

    func sizeOfDirectory(at url: URL) throws -> Int64 {
        bytes
    }
}
