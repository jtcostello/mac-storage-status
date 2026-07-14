import StorageStatusCore
import SwiftUI

struct StorageMenuView: View {
    @ObservedObject var model: StorageMenuModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.bottom, 12)

            Divider()

            VStack(spacing: 0) {
                Text("Folders")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 7)

                if model.folderRows.isEmpty {
                    Text("Folder sizes unavailable")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 7)
                } else {
                    ForEach(model.folderRows) { row in
                        HStack {
                            Text(row.name)
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(row.size)
                                .foregroundStyle(.secondary)
                        }
                        .font(.system(size: 13, weight: .regular))
                        .padding(.vertical, 7)
                    }
                }
            }
            .padding(.top, 7)
        }
        .frame(width: 300, height: 170, alignment: .topLeading)
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var header: some View {
        if let snapshot = model.currentOverallSnapshot {
            HStack(alignment: .firstTextBaseline) {
                Text(snapshot.availableDescription)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(availableStorageColor(for: snapshot.availableBytes))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Text("available")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Text("of \(snapshot.totalDescription) total")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(.top, 1)

            if let sessionDelta = model.sessionDeltaDescription {
                Text(sessionDelta.text)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(sessionDelta.color)
                    .padding(.top, 6)
            }
        } else {
            Text(model.statusText)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(height: 48, alignment: .leading)
        }
    }

    private func availableStorageColor(for availableBytes: Int64) -> Color {
        if availableBytes < 10_000_000_000 {
            return Color(red: 0.58, green: 0.02, blue: 0.02)
        }

        if availableBytes < 20_000_000_000 {
            return Color(red: 0.68, green: 0.28, blue: 0.00)
        }

        return .primary
    }
}

@MainActor
final class StorageMenuModel: ObservableObject {
    struct FolderRow: Identifiable {
        let id: String
        let name: String
        let size: String
    }

    struct SessionDeltaDescription {
        let text: String
        let color: Color
    }

    private enum SessionDelta {
        static let calmRangeBytes: Int64 = 500_000_000
    }

    @Published private(set) var baselineOverallSnapshot: StorageSnapshot?
    @Published private(set) var currentOverallSnapshot: StorageSnapshot?
    @Published private(set) var folderUsages: [FolderUsage] = []
    @Published private(set) var isRefreshingOverall = false
    @Published private(set) var isRefreshingFolders = false
    @Published private(set) var errorMessage: String?

    private let monitor: SessionStorageMonitor

    init(monitor: SessionStorageMonitor) {
        self.monitor = monitor
    }

    var statusText: String {
        if isRefreshingOverall {
            return "Checking storage"
        }

        return errorMessage ?? "Storage is unavailable right now"
    }

    var folderRows: [FolderRow] {
        folderUsages.map { folder in
            FolderRow(
                id: folder.id,
                name: folder.target.name,
                size: folder.description
            )
        }
    }

    var sessionDeltaDescription: SessionDeltaDescription? {
        guard let baselineOverallSnapshot, let currentOverallSnapshot else {
            return nil
        }

        let delta = currentOverallSnapshot.availableBytes - baselineOverallSnapshot.availableBytes
        guard delta != 0 else {
            return SessionDeltaDescription(text: "No storage change this session", color: .secondary)
        }

        let amount = StorageByteFormatter.string(forBytes: abs(delta))
        let color: Color = abs(delta) > SessionDelta.calmRangeBytes ? (delta > 0 ? .green : .red) : .secondary
        if delta > 0 {
            return SessionDeltaDescription(text: "\(amount) freed this session", color: color)
        }

        return SessionDeltaDescription(text: "\(amount) used this session", color: color)
    }

    func captureBaselineIfNeeded() {
        guard baselineOverallSnapshot == nil else {
            return
        }

        refreshOverall(setBaseline: true)
    }

    func refreshOverall(setBaseline: Bool = false) {
        guard !isRefreshingOverall else {
            return
        }

        isRefreshingOverall = true
        errorMessage = nil
        defer { isRefreshingOverall = false }

        if let snapshot = try? monitor.currentOverallSnapshot() {
            if setBaseline || baselineOverallSnapshot == nil {
                baselineOverallSnapshot = snapshot
            }
            currentOverallSnapshot = snapshot
        } else {
            errorMessage = "Storage is unavailable right now"
        }
    }

    func refreshFolders() {
        guard !isRefreshingFolders else {
            return
        }

        isRefreshingFolders = true
        let monitor = monitor
        Task.detached(priority: .utility) {
            let folders = monitor.currentFolderUsages()

            await MainActor.run {
                self.isRefreshingFolders = false
                self.folderUsages = folders
            }
        }
    }
}
