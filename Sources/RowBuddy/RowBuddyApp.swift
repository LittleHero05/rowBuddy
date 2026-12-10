import SwiftUI

@main
struct RowBuddyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // The UI lives in the status item popover managed by AppDelegate.
        Settings { EmptyView() }
    }
}
