import AppKit
import Observation
import SwiftUI

/// Owns the menu bar status item and its popover. Unlike SwiftUI's MenuBarExtra,
/// a popover we control can stay open while the Finder picker is showing.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = ProjectStore()
    private var statusItem: NSStatusItem!
    private let popover = NSPopover()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let args = CommandLine.arguments
        if let i = args.firstIndex(of: "--screenshots") {
            Screenshots.run(outputDir: i + 1 < args.count ? args[i + 1] : "docs/images")
            exit(0)
        }

        NSApp.setActivationPolicy(.accessory)

        let hosting = NSHostingController(rootView: RootView().environment(store))
        hosting.sizingOptions = .preferredContentSize
        popover.contentViewController = hosting
        popover.behavior = .transient
        popover.animates = true

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.target = self
            button.action = #selector(togglePopover)
            button.imagePosition = .imageLeading
        }

        store.modalPresenter = { [weak self] present in self?.runKeepingPopoverOpen(present) }
        updateStatusItem()
    }

    func applicationWillTerminate(_ notification: Notification) {
        store.pauseAllTimers()
    }

    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            showPopover()
        }
    }

    private func showPopover() {
        guard let button = statusItem.button else { return }
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    /// Runs a modal (e.g. NSOpenPanel) without the popover closing underneath it.
    private func runKeepingPopoverOpen(_ present: () -> Void) {
        let previous = popover.behavior
        popover.behavior = .applicationDefined
        present()
        popover.behavior = previous
        if !popover.isShown { showPopover() }
        popover.contentViewController?.view.window?.makeKey()
    }

    /// Keeps the menu bar label ("R40") in sync with the store.
    private func updateStatusItem() {
        guard let button = statusItem?.button else { return }
        withObservationTracking {
            let project = store.activeProject
            let symbol: String
            if project?.isIncreaseNext == true {
                symbol = "arrow.up.circle.fill"   // glanceable "increase on the next row"
            } else {
                symbol = project?.isTimerRunning == true ? "circle.hexagongrid.fill" : "circle.hexagongrid"
            }
            let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Row Buddy")
            image?.isTemplate = true
            button.image = image
            button.title = project.map { " R\($0.currentRow)" } ?? ""
            button.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        } onChange: { [weak self] in
            DispatchQueue.main.async { self?.updateStatusItem() }
        }
    }
}
