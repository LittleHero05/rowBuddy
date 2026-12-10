import SwiftUI

struct ProjectDetailView: View {
    @Environment(ProjectStore.self) private var store
    let project: Project
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()

            VStack(spacing: 14) {
                timerRow

                HStack(spacing: 10) {
                    CounterCard(
                        title: "Current Row",
                        value: project.currentRow,
                        subtitle: rowSubtitle,
                        highlighted: project.isIncreaseNext,
                        badge: project.isIncreaseNext ? "Increase next" : nil,
                        onDecrement: { store.decrementRow(project.id) },
                        onIncrement: { store.incrementRow(project.id) },
                        decrementShortcut: "-",
                        incrementShortcut: "="
                    )
                    if project.hasIncreaseSchedule {
                        CounterCard(
                            title: "Increases",
                            value: project.increasesReached,
                            subtitle: project.totalIncreases.map { "of \($0)" } ?? "every \(project.increaseEvery ?? 0) rows"
                        )
                    } else {
                        CounterCard(
                            title: "Increments",
                            value: project.increments,
                            onDecrement: { store.decrementRepeat(project.id) },
                            onIncrement: { store.incrementRepeat(project.id) }
                        )
                    }
                }

                patternButton
            }
            .padding(14)
        }
    }

    /// "Increase on the next row" / "Next increase in 4 rows" / "All increases done".
    private var rowSubtitle: String? {
        guard project.hasIncreaseSchedule else { return nil }
        guard let n = project.rowsUntilNextIncrease else { return "All increases done" }
        return n == 1 ? "Increase on the next row" : "Next increase in \(n) rows"
    }

    private var header: some View {
        HStack(spacing: 8) {
            Button {
                store.showList()
            } label: {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.borderless)
            .keyboardShortcut(.escape, modifiers: [])
            .help("All projects")

            Text(project.name)
                .font(.headline)
                .lineLimit(1)

            Spacer()

            Button(action: onEdit) {
                Image(systemName: "pencil")
            }
            .buttonStyle(.borderless)
            .help("Edit project")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var timerRow: some View {
        HStack {
            Label("Total time", systemImage: "clock")
                .foregroundStyle(.secondary)
            Spacer()
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(TimeFormat.string(project.elapsed(at: context.date)))
                    .monospacedDigit()
                    .foregroundStyle(project.isTimerRunning ? .primary : .secondary)
            }
            Button {
                store.toggleTimer(project.id)
            } label: {
                Image(systemName: project.isTimerRunning ? "pause.fill" : "play.fill")
                    .frame(width: 14)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.circle)
            .tint(project.isTimerRunning ? .accentColor : nil)
            .help(project.isTimerRunning ? "Pause timer" : "Start timer")
        }
        .font(.callout)
    }

    @ViewBuilder
    private var patternButton: some View {
        let linked = project.patternPath != nil
        let missing = linked && !project.patternExists
        VStack(spacing: 4) {
            Button {
                store.openPattern(project.id)
            } label: {
                Label(linked && !missing ? "Open Pattern" : "Link Pattern…",
                      systemImage: linked && !missing ? "doc.text" : "link")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            if missing {
                Label("Pattern not found at its saved location", systemImage: "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(.orange)
            } else if let url = project.patternURL {
                Text(url.lastPathComponent)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
    }
}
