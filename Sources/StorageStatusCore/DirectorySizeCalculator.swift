import Foundation

public struct FolderTarget: Equatable, Identifiable, Sendable {
    public let name: String
    public let url: URL

    public init(name: String, url: URL) {
        self.name = name
        self.url = url
    }

    public var id: String {
        url.path
    }
}

public struct FolderUsage: Equatable, Identifiable, Sendable {
    public let target: FolderTarget
    public let bytes: Int64

    public init(target: FolderTarget, bytes: Int64) {
        self.target = target
        self.bytes = bytes
    }

    public var id: String {
        target.id
    }

    public var description: String {
        StorageByteFormatter.string(forBytes: bytes)
    }
}

public protocol DirectorySizeCalculating: Sendable {
    func sizeOfDirectory(at url: URL) throws -> Int64
}

public struct FileManagerDirectorySizeCalculator: DirectorySizeCalculating, @unchecked Sendable {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func sizeOfDirectory(at url: URL) throws -> Int64 {
        let resourceKeys: Set<URLResourceKey> = [
            .isRegularFileKey,
            .fileAllocatedSizeKey,
            .totalFileAllocatedSizeKey
        ]

        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: Array(resourceKeys),
            options: [.skipsHiddenFiles, .skipsPackageDescendants],
            errorHandler: { _, _ in true }
        ) else {
            return 0
        }

        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            let values = try? fileURL.resourceValues(forKeys: resourceKeys)
            guard values?.isRegularFile == true else {
                continue
            }

            let size = values?.totalFileAllocatedSize ?? values?.fileAllocatedSize ?? 0
            total += Int64(size)
        }

        return total
    }
}
