import SwiftUI

struct ContentView: View {
    @ObservedObject private var themeManager: ThemeManager

    init(themeManager: ThemeManager) {
        self.themeManager = themeManager
    }

    var body: some View {
        CodeEditorContainer(themeManager: themeManager)
            .frame(minWidth: 960, minHeight: 620)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
