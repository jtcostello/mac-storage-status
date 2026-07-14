import Foundation

public struct StorageSnapshot: Equatable, Sendable {
    public let availableBytes: Int64
    public let totalBytes: Int64

    public init(availableBytes: Int64, totalBytes: Int64) {
        self.availableBytes = availableBytes
        self.totalBytes = totalBytes
    }

    public var availableDescription: String {
        StorageByteFormatter.string(forBytes: availableBytes)
    }

    public var totalDescription: String {
        StorageByteFormatter.string(forBytes: totalBytes)
    }
}

public struct VolumeCapacityValues: Equatable, Sendable {
    public let importantAvailableBytes: Int64?
    public let availableBytes: Int64?
    public let totalBytes: Int64?

    public init(
        importantAvailableBytes: Int64?,
        availableBytes: Int64?,
        totalBytes: Int64?
    ) {
        self.importantAvailableBytes = importantAvailableBytes
        self.availableBytes = availableBytes
        self.totalBytes = totalBytes
    }
}

public protocol VolumeCapacityLoading: Sendable {
    func capacityValues(for volumeURL: URL) throws -> VolumeCapacityValues
}

public struct URLVolumeCapacityLoader: VolumeCapacityLoading {
    public init() {}

    public func capacityValues(for volumeURL: URL) throws -> VolumeCapacityValues {
        // URL caches resource values on the instance. Rebuild it so repeated menu
        // openings read the current filesystem capacity instead of launch-time data.
        let freshVolumeURL = URL(fileURLWithPath: volumeURL.path, isDirectory: true)
        let keys: Set<URLResourceKey> = [
            .volumeAvailableCapacityForImportantUsageKey,
            .volumeAvailableCapacityKey,
            .volumeTotalCapacityKey
        ]
        let values = try freshVolumeURL.resourceValues(forKeys: keys)

        return VolumeCapacityValues(
            importantAvailableBytes: values.volumeAvailableCapacityForImportantUsage,
            availableBytes: values.volumeAvailableCapacity.map(Int64.init),
            totalBytes: values.volumeTotalCapacity.map(Int64.init)
        )
    }
}

public enum StorageMonitorError: Error, Equatable, LocalizedError, Sendable {
    case missingAvailableCapacity
    case missingTotalCapacity

    public var errorDescription: String? {
        switch self {
        case .missingAvailableCapacity:
            "Storage available space is not available right now."
        case .missingTotalCapacity:
            "Storage total size is not available right now."
        }
    }
}

public final class StorageMonitor: @unchecked Sendable {
    private let volumeURL: URL
    private let loader: any VolumeCapacityLoading

    public init(
        volumeURL: URL = URL(fileURLWithPath: "/"),
        loader: any VolumeCapacityLoading = URLVolumeCapacityLoader()
    ) {
        self.volumeURL = volumeURL
        self.loader = loader
    }

    public func currentSnapshot() throws -> StorageSnapshot {
        let values = try loader.capacityValues(for: volumeURL)

        guard let availableBytes = values.availableBytes ?? values.importantAvailableBytes else {
            throw StorageMonitorError.missingAvailableCapacity
        }

        guard let totalBytes = values.totalBytes else {
            throw StorageMonitorError.missingTotalCapacity
        }

        return StorageSnapshot(
            availableBytes: availableBytes,
            totalBytes: totalBytes
        )
    }
}
