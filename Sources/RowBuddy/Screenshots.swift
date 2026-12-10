import AppKit
import SwiftUI

/// Renders README screenshots with sample data (never touches your real projects).
/// Usage: .build/release/RowBuddy --screenshots docs/images
@MainActor
enum Screenshots {
    static func run(outputDir: String) {
        let out = URL(fileURLWithPath: outputDir, isDirectory: true)
        try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("RowBuddyScreenshots-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        let patternFile = tmp.appendingPathComponent("Cozy Hood Pattern.pdf")
        FileManager.default.createFile(atPath: patternFile.path, contents: Data())

        let now = Date()
        var hood = Project(name: "Cozy Hood")
        hood.currentRow = 40
        hood.increaseEvery = 10
        hood.firstIncreaseRow = 11
        hood.totalIncreases = 8
        hood.accumulatedSeconds = 4 * 3600 + 12 * 60 + 37
        hood.patternPath = patternFile.path
        hood.lastOpened = now

        var scarf = Project(name: "Striped Scarf")
        scarf.currentRow = 24
        scarf.increments = 3
        scarf.accumulatedSeconds = 2 * 3600 + 5 * 60
        scarf.lastOpened = now.addingTimeInterval(-3600)

        var blanket = Project(name: "Baby Blanket")
        blanket.currentRow = 87
        blanket.accumulatedSeconds = 9 * 3600 + 48 * 60
        blanket.lastOpened = now.addingTimeInterval(-7200)

        let dataFile = tmp.appendingPathComponent("projects.json")
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try? encoder.encode([hood, scarf, blanket]).write(to: dataFile)

        let store = ProjectStore(fileURL: dataFile)
        let hoodID = store.projects[0].id

        render(ProjectListView { _ in }, store: store, to: out.appendingPathComponent("list.png"))

        store.selectedProjectID = hoodID
        render(ProjectDetailView(project: store.projects[0]) {}, store: store,
               to: out.appendingPathComponent("increase-next.png"))
        render(ProjectDetailView(project: store.projects[0]) {}, store: store,
               to: out.appendingPathComponent("increase-next-dark.png"), dark: true)

        for _ in 0..<5 { store.incrementRow(hoodID) }   // row 45: between increases
        render(ProjectDetailView(project: store.projects[0]) {}, store: store,
               to: out.appendingPathComponent("project.png"))

        render(ProjectEditView(projectID: hoodID) {}, store: store,
               to: out.appendingPathComponent("edit.png"))

        try? FileManager.default.removeItem(at: tmp)
        print("Screenshots written to \(out.path)")
    }

    private static func render<V: View>(_ view: V, store: ProjectStore, to url: URL, dark: Bool = false) {
        let appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        let host = NSHostingView(rootView:
            view
                .environment(store)
                .frame(width: 340)
                .background(Color(nsColor: .windowBackgroundColor))
                .environment(\.controlActiveState, .key)
        )
        host.appearance = appearance
        let size = host.fittingSize
        host.frame = NSRect(origin: .zero, size: size)

        let window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = appearance
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))   // let onAppear/animations settle
        host.layoutSubtreeIfNeeded()

        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return }
        host.cacheDisplay(in: host.bounds, to: rep)
        let panel = NSImage(size: size)
        panel.addRepresentation(rep)

        // Frame it like a macOS popover: rounded corners + soft shadow on a transparent canvas.
        let pad: CGFloat = 28
        let canvasSize = NSSize(width: size.width + pad * 2, height: size.height + pad * 2)
        let scale = CGFloat(rep.pixelsWide) / size.width
        guard let canvas = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(canvasSize.width * scale), pixelsHigh: Int(canvasSize.height * scale),
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return }
        canvas.size = canvasSize

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: canvas)
        let rect = NSRect(x: pad, y: pad, width: size.width, height: size.height)
        let path = NSBezierPath(roundedRect: rect, xRadius: 12, yRadius: 12)
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.28)
        shadow.shadowBlurRadius = 18
        shadow.shadowOffset = NSSize(width: 0, height: -6)
        NSGraphicsContext.saveGraphicsState()
        shadow.set()
        NSColor.windowBackgroundColor.setFill()
        path.fill()
        NSGraphicsContext.restoreGraphicsState()
        path.addClip()
        panel.draw(in: rect)
        NSColor.separatorColor.setStroke()
        path.lineWidth = 0.5
        path.stroke()
        NSGraphicsContext.restoreGraphicsState()

        try? canvas.representation(using: .png, properties: [:])?.write(to: url)
        window.close()
    }
}
