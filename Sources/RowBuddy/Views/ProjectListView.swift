import SwiftUI

struct ProjectListView: View {
    @Environment(ProjectStore.self) private var store
    var onCreate: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Row Buddy")
                    .font(.headline)
                Spacer()
                Button {
                    onCreate(store.addProject())
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.borderless)
                .help("New project")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            Divider()

            if store.projects.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "square.stack.3d.up")
                        .font(.largeTitle)
                        .foregroundStyle(.tertiary)
                    Text("No projects yet")
                        .foregroundStyle(.secondary)
                    Button("New Project") { onCreate(store.addProject()) }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(store.sortedProjects) { project in
                            ProjectRow(project: project) { store.open(project.id) }
                        }
                    }
                    .padding(6)
                }
                .frame(maxHeight: 300)
                .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            HStack {
                Spacer()
                Button("Quit Row Buddy") { NSApp.terminate(nil) }
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
                    .keyboardShortcut("q")
            }
            .font(.callout)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
    }
}

private struct ProjectRow: View {
    let project: Project
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(project.name)
                        .lineLimit(1)
                    Text("Row \(project.currentRow)  ·  \(TimeFormat.string(project.elapsed()))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                Spacer()
                if project.isIncreaseNext {
                    Text("Increase next")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(Color.rowBuddyHighlight, in: Capsule())
                        .foregroundStyle(.white)
                }
                if project.isTimerRunning {
                    Image(systemName: "timer")
                        .foregroundStyle(.tint)
                }
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(hovering ? AnyShapeStyle(.quaternary) : AnyShapeStyle(.clear))
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}
