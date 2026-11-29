import SwiftUI
import SwiftData
import AppIntents

@main
struct MindbookApp: App {
    init() {
        MindbookShortcuts.updateAppShortcutParameters()
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(SharedContainer.container)
    }
}
