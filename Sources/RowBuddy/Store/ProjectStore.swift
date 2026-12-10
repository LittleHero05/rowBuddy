import AppKit
import Foundation
import Observation

@MainActor
@Observable
final class ProjectStore {
    private(set) var projects: [Project] = []
    /// Project currently shown in the detail view (nil = list view).
    var selectedProjectID: UUID?

    private let fileURL: URL
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    /// Set by AppDelegate: runs a modal while keeping the popover open.
    @ObservationIgnored var modalPresenter: (( () -> Void) -> Void)?

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            self.fileURL = support.appendingPathComponent("RowBuddy/projects.json")
        }
        load()
        observeSystemEvents()
    }

    // MARK: - Derived

    var sortedProjects: [Project] {
        projects.sorted { $0.lastOpened > $1.lastOpened }
    }

    /// The most recently opened project; shown in the menu bar.
    var activeProject: Project? {
        projects.max { $0.lastOpened < $1.lastOpened }
    }

    var selectedProject: Project? {
        selectedProjectID.flatMap { id in projects.first { $0.id == id } }
    }

    // MARK: - Navigation

    func open(_ id: UUID) {
        update(id) { $0.lastOpened = Date() }
        selectedProjectID = id
    }

    func showList() { selectedProjectID = nil }

    // MARK: - CRUD

    @discardableResult
    func addProject(named name: String = "") -> UUID {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let project = Project(name: trimmed.isEmpty ? "Project \(projects.count + 1)" : trimmed)
        projects.append(project)
        save()
        return project.id
    }

    func delete(_ id: UUID) {
        projects.removeAll { $0.id == id }
        if selectedProjectID == id { selectedProjectID = nil }
        save()
    }

    func rename(_ id: UUID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        update(id) { $0.name = trimmed }
    }

    /// Sets (or clears, with every = nil) the increase schedule.
    func setIncreaseSchedule(_ id: UUID, every: Int?, firstRow: Int?, total: Int?) {
        update(id) { p in
            if let every, every > 0 {
                p.increaseEvery = every
                p.firstIncreaseRow = firstRow.map { max(1, $0) }
                p.totalIncreases = total.flatMap { $0 > 0 ? $0 : nil }
            } else {
                p.increaseEvery = nil
                p.firstIncreaseRow = nil
                p.totalIncreases = nil
            }
        }
    }

    // MARK: - Counters

    func incrementRow(_ id: UUID) {
        update(id) { $0.currentRow += 1 }
    }

    func decrementRow(_ id: UUID) {
        update(id) { $0.currentRow = max(0, $0.currentRow - 1) }
    }

    /// Manual Increments counter (only used when there's no increase schedule).
    func incrementRepeat(_ id: UUID) {
        update(id) { p in
            guard !p.hasIncreaseSchedule else { return }
            p.increments += 1
        }
    }

    func decrementRepeat(_ id: UUID) {
        update(id) { p in
            guard !p.hasIncreaseSchedule else { return }
            p.increments = max(0, p.increments - 1)
        }
    }

    func resetCounters(_ id: UUID) {
        update(id) { p in
            p.currentRow = 0
            p.increments = 0
        }
    }

    // MARK: - Timer

    func toggleTimer(_ id: UUID) {
        guard let project = projects.first(where: { $0.id == id }) else { return }
        if project.isTimerRunning {
            pauseTimer(id)
        } else {
            // Only one timer runs at a time.
            pauseAllTimers(saving: false)
            update(id) { $0.timerStartedAt = Date() }
        }
    }

    func pauseTimer(_ id: UUID) {
        update(id) { Self.pause(&$0) }
    }

    func resetTimer(_ id: UUID) {
        update(id) { p in
            p.accumulatedSeconds = 0
            p.timerStartedAt = p.timerStartedAt == nil ? nil : Date()
        }
    }

    func pauseAllTimers(saving: Bool = true) {
        var changed = false
        for i in projects.indices where projects[i].isTimerRunning {
            Self.pause(&projects[i])
            changed = true
        }
        if changed && saving { save() }
    }

    private static func pause(_ p: inout Project) {
        guard let start = p.timerStartedAt else { return }
        p.accumulatedSeconds += Date().timeIntervalSince(start)
        p.timerStartedAt = nil
    }

    // MARK: - Pattern

    /// Shows a Finder picker for a pattern file or folder.
    func choosePattern(_ id: UUID) {
        let panel = NSOpenPanel()
        panel.title = "Choose a pattern file or folder"
        panel.prompt = "Choose"
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        var chosen: URL?
        let present = {
            NSApp.activate(ignoringOtherApps: true)
            if panel.runModal() == .OK { chosen = panel.url }
        }
        if let modalPresenter { modalPresenter(present) } else { present() }
        if let url = chosen {
            update(id) { $0.patternPath = url.path }
        }
    }

    func clearPattern(_ id: UUID) {
        update(id) { $0.patternPath = nil }
    }

    /// Opens the pattern in its default app, or asks for one if none is linked.
    func openPattern(_ id: UUID) {
        guard let project = projects.first(where: { $0.id == id }) else { return }
        if let url = project.patternURL, project.patternExists {
            NSWorkspace.shared.open(url)
        } else {
            choosePattern(id)
        }
    }

    // MARK: - Persistence

    private func update(_ id: UUID, _ change: (inout Project) -> Void) {
        guard let i = projects.firstIndex(where: { $0.id == id }) else { return }
        change(&projects[i])
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            projects = try decoder.decode([Project].self, from: data)
        } catch {
            NSLog("RowBuddy: failed to decode projects: \(error)")
        }
    }

    func save() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            try encoder.encode(projects).write(to: fileURL, options: .atomic)
        } catch {
            NSLog("RowBuddy: failed to save projects: \(error)")
        }
    }

    // MARK: - System events

    private func observeSystemEvents() {
        let ws = NSWorkspace.shared.notificationCenter
        observers.append(ws.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.pauseAllTimers() }
        })
        observers.append(NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.pauseAllTimers() }
        })
    }
}
