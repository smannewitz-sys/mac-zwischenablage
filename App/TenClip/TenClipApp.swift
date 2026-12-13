import SwiftUI

@main
struct TenClipApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        MenuBarExtra("TenClip", systemImage: "list.clipboard") {
            MenuView(model: model)
        }
        .menuBarExtraStyle(.window)
    }
}
