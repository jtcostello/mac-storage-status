import AppKit
import StorageStatusCore
import SwiftUI

@MainActor
final class StatusItemController: NSObject {
    private enum Layout {
        static let menuContentWidth: CGFloat = 332
        static let menuContentHeight: CGFloat = 220
    }

    private let statusItem: NSStatusItem
    private let menu: NSMenu
    private let model: StorageMenuModel
    private let storageHostingView: NSHostingView<StorageMenuView>
    private var overallRefreshTimer: Timer?
    private var folderRefreshTimer: Timer?

    override init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        menu = NSMenu()
        model = StorageMenuModel(monitor: SessionStorageMonitor())
        storageHostingView = NSHostingView(rootView: StorageMenuView(model: model))
        super.init()

        configureStatusItem()
        configureMenu()
        model.captureBaselineIfNeeded()
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else {
            return
        }

        button.image = DriveIcon.makeTemplateImage()
        button.toolTip = "Storage"
        statusItem.menu = menu
    }

    private func configureMenu() {
        menu.delegate = self

        let storageItem = NSMenuItem()
        storageHostingView.frame = NSRect(
            x: 0,
            y: 0,
            width: Layout.menuContentWidth,
            height: Layout.menuContentHeight
        )
        storageItem.view = storageHostingView
        menu.addItem(storageItem)
        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit Storage Status",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

extension StatusItemController: NSMenuDelegate {
    nonisolated func menuWillOpen(_ menu: NSMenu) {
        MainActor.assumeIsolated {
            model.refreshOverall()
            model.refreshFolders()
            startRefreshTimers()
        }
    }

    nonisolated func menuDidClose(_ menu: NSMenu) {
        MainActor.assumeIsolated {
            stopRefreshTimers()
        }
    }
}

private extension StatusItemController {
    func startRefreshTimers() {
        stopRefreshTimers()

        let overallTimer = Timer(timeInterval: 2, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.model.refreshOverall()
            }
        }
        RunLoop.main.add(overallTimer, forMode: .common)
        RunLoop.main.add(overallTimer, forMode: .eventTracking)
        overallRefreshTimer = overallTimer

        let folderTimer = Timer(timeInterval: 6, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.model.refreshFolders()
            }
        }
        RunLoop.main.add(folderTimer, forMode: .common)
        RunLoop.main.add(folderTimer, forMode: .eventTracking)
        folderRefreshTimer = folderTimer
    }

    func stopRefreshTimers() {
        overallRefreshTimer?.invalidate()
        overallRefreshTimer = nil
        folderRefreshTimer?.invalidate()
        folderRefreshTimer = nil
    }
}
