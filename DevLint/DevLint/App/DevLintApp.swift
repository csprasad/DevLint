import AppKit
import SwiftUI

@main
struct DevLintApp: App {
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView(themeManager: themeManager)
                .onAppear {
                    themeManager.applyAppearance()
                    DispatchQueue.main.async {
                        guard let window = NSApp.windows.first else { return }
                        window.title = "DevLint"
                        window.titleVisibility = .visible
                        window.minSize = NSSize(width: 900, height: 600)
                        if window.frame.width < 900 || window.frame.height < 600 {
                            window.setContentSize(NSSize(width: 1180, height: 760))
                        }
                    }
                }
        }
        .windowStyle(DefaultWindowStyle())
        .commands {
            ToolbarCommands()
        }
    }
}
