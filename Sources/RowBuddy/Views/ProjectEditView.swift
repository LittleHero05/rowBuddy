import SwiftUI

struct ProjectEditView: View {
    @Environment(ProjectStore.self) private var store
    let projectID: UUID
    var onDone: () -> Void

    @State private var name = ""
    @State private var increasesEnabled = false
    @State private var increaseEvery = 10
    @State private var firstIncreaseRow = 11
    @State private var firstRowEdited = false
    @State private var limitTotal = false
    @State private var totalIncreases = 6
    @State private var confirmingDelete = false
    @FocusState private var nameFocused: Bool

    private var project: Project? { store.projects.first { $0.id == projectID } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Edit Project").font(.headline)
                Spacer()
                Button("Done", action: commit)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            Divider()

            VStack(alignment: .leading, spacing: 14) {
                section("Name") {
                    TextField("Project name", text: $name)
                        .textFieldStyle(.roundedBorder)
                        .focused($nameFocused)
                }

                section("Increases") {
                    Toggle("Track increase rows", isOn: $increasesEnabled)
                    if increasesEnabled {
                        Grid(alignment: .leading, verticalSpacing: 6) {
                            GridRow {
                                Text("Every")
                                Stepper(value: $increaseEvery, in: 1...999) {
                                    Text("\(increaseEvery) rows").monospacedDigit()
                                }
                            }
                            GridRow {
                                Text("First on row")
                                Stepper(value: firstRowBinding, in: 1...9999) {
                                    Text("\(firstIncreaseRow)").monospacedDigit()
                                }
                            }
                            GridRow {
                                Toggle("Total", isOn: $limitTotal)
                                Stepper(value: $totalIncreases, in: 1...999) {
                                    Text(limitTotal ? "\(totalIncreases) increases" : "No limit")
                                        .monospacedDigit()
                                        .foregroundStyle(limitTotal ? .primary : .secondary)
                                }
                                .disabled(!limitTotal)
                            }
                        }
                        Text(previewText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("Highlights the rows where your pattern says to increase, like every 10 rows.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                section("Pattern") {
                    HStack {
                        Text(project?.patternURL?.lastPathComponent ?? "None")
                            .foregroundStyle(project?.patternPath == nil ? .secondary : .primary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        if project?.patternPath != nil {
                            Button("Remove") { store.clearPattern(projectID) }
                                .controlSize(.small)
                        }
                        Button("Choose…") { store.choosePattern(projectID) }
                            .controlSize(.small)
                    }
                }

                Divider()

                if confirmingDelete {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Delete “\(project?.name ?? name)”? Its counters and time will be removed. This can’t be undone.")
                            .font(.callout)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Spacer()
                            Button("Cancel") { confirmingDelete = false }
                                .keyboardShortcut(.cancelAction)
                            Button("Delete Project", role: .destructive) {
                                onDone()
                                store.delete(projectID)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)
                        }
                    }
                    .padding(10)
                    .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                    .controlSize(.small)
                } else {
                    HStack {
                        Button("Reset Counters") { store.resetCounters(projectID) }
                        Button("Reset Timer") { store.resetTimer(projectID) }
                        Spacer()
                        Button("Delete…", role: .destructive) { confirmingDelete = true }
                            .foregroundStyle(.red)
                    }
                    .controlSize(.small)
                }
            }
            .padding(14)
        }
        .onAppear(perform: loadValues)
        .onChange(of: increaseEvery) { _, every in
            if !firstRowEdited { firstIncreaseRow = every + 1 }
        }
        .animation(.snappy(duration: 0.2), value: confirmingDelete)
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            content()
        }
    }

    /// Editing "First on row" stops it from following "Every" automatically.
    private var firstRowBinding: Binding<Int> {
        Binding(
            get: { firstIncreaseRow },
            set: { firstIncreaseRow = $0; firstRowEdited = true }
        )
    }

    private var previewText: String {
        var rows = (0..<(limitTotal ? min(totalIncreases, 4) : 4)).map { firstIncreaseRow + $0 * increaseEvery }
        var text = "Increase on rows " + rows.map(String.init).joined(separator: ", ")
        if !limitTotal || totalIncreases > 4 { text += "…" }
        if limitTotal {
            rows = [firstIncreaseRow + (totalIncreases - 1) * increaseEvery]
            text += " (last on row \(rows[0]))"
        }
        return text
    }

    private func loadValues() {
        guard let project else { return }
        name = project.name
        increasesEnabled = project.hasIncreaseSchedule
        increaseEvery = project.increaseEvery ?? 10
        firstIncreaseRow = project.firstIncreaseRow ?? increaseEvery + 1
        firstRowEdited = project.firstIncreaseRow.map { $0 != increaseEvery + 1 } ?? false
        limitTotal = project.totalIncreases != nil
        totalIncreases = project.totalIncreases ?? 6
        nameFocused = true
    }

    private func commit() {
        store.rename(projectID, to: name)
        store.setIncreaseSchedule(
            projectID,
            every: increasesEnabled ? increaseEvery : nil,
            firstRow: firstIncreaseRow,
            total: limitTotal ? totalIncreases : nil
        )
        onDone()
    }
}
