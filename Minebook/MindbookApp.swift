import SwiftUI
import SwiftData

@main
struct MindbookApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(SharedContainer.container)
    }
}
