import SwiftUI

/// Content of the menu bar panel. Uses simple state-based navigation,
/// which behaves better inside a MenuBarExtra than NavigationStack.
struct RootView: View {
    @Environment(ProjectStore.self) private var store
    @State private var editingID: UUID?

    var body: some View {
        Group {
            if let id = editingID, store.projects.contains(where: { $0.id == id }) {
                ProjectEditView(projectID: id) { editingID = nil }
            } else if let project = store.selectedProject {
                ProjectDetailView(project: project) { editingID = project.id }
            } else {
                ProjectListView { newID in
                    store.open(newID)
                    editingID = newID
                }
            }
        }
        .frame(width: 340)
        .animation(.snappy(duration: 0.2), value: store.selectedProjectID)
        .animation(.snappy(duration: 0.2), value: editingID)
    }
}
