import SwiftUI

@main
struct DevLintApp: App {
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView(themeManager: themeManager)
                .frame(minWidth: 1000, minHeight: 640)
                .onAppear {
                    themeManager.applyAppearance()
                    guard let window = NSApp.windows.first else { return }
                    window.title = "DevLint"
                    window.setContentSize(NSSize(width: 1200, height: 760))
                    window.minSize = NSSize(width: 1000, height: 640)
                }
        }
        .windowStyle(HiddenTitleBarWindowStyle())
        .commands {
            ToolbarCommands()
        }
    }
}
