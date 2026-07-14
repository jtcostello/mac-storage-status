import Foundation
import Testing

@testable import StorageStatusCore

struct StorageMonitorTests {
    @Test func prefersStandardAvailableCapacityForResponsiveChanges() throws {
        let monitor = StorageMonitor(
            loader: StubLoader(
                values: VolumeCapacityValues(
                    importantAvailableBytes: 90,
                    availableBytes: 50,
                    totalBytes: 100
                )
            )
        )

        let snapshot = try monitor.currentSnapshot()

        #expect(snapshot == StorageSnapshot(availableBytes: 50, totalBytes: 100))
    }

    @Test func fallsBackToImportantAvailableCapacity() throws {
        let monitor = StorageMonitor(
            loader: StubLoader(
                values: VolumeCapacityValues(
                    importantAvailableBytes: 90,
                    availableBytes: nil,
                    totalBytes: 100
                )
            )
        )

        let snapshot = try monitor.currentSnapshot()

        #expect(snapshot == StorageSnapshot(availableBytes: 90, totalBytes: 100))
    }

    @Test func throwsWhenAvailableCapacityIsMissing() {
        let monitor = StorageMonitor(
            loader: StubLoader(
                values: VolumeCapacityValues(
                    importantAvailableBytes: nil,
                    availableBytes: nil,
                    totalBytes: 100
                )
            )
        )

        #expect(throws: StorageMonitorError.missingAvailableCapacity) {
            try monitor.currentSnapshot()
        }
    }

    @Test func readsCapacityAgainForEverySnapshot() throws {
        let loader = SequencedLoader(values: [
            VolumeCapacityValues(
                importantAvailableBytes: nil,
                availableBytes: 50,
                totalBytes: 100
            ),
            VolumeCapacityValues(
                importantAvailableBytes: nil,
                availableBytes: 40,
                totalBytes: 100
            )
        ])
        let monitor = StorageMonitor(loader: loader)

        #expect(try monitor.currentSnapshot().availableBytes == 50)
        #expect(try monitor.currentSnapshot().availableBytes == 40)
    }
}

private struct StubLoader: VolumeCapacityLoading {
    let values: VolumeCapacityValues

    func capacityValues(for volumeURL: URL) throws -> VolumeCapacityValues {
        values
    }
}

private final class SequencedLoader: VolumeCapacityLoading, @unchecked Sendable {
    private let lock = NSLock()
    private var values: [VolumeCapacityValues]

    init(values: [VolumeCapacityValues]) {
        self.values = values
    }

    func capacityValues(for volumeURL: URL) throws -> VolumeCapacityValues {
        lock.lock()
        defer { lock.unlock() }
        return values.removeFirst()
    }
}
