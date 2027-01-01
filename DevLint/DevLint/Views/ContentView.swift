import SwiftUI

struct ContentView: View {
    @ObservedObject var themeManager: ThemeManager

    var body: some View {
        CodeEditorContainer(themeManager: themeManager)
            .frame(minWidth: 900, minHeight: 600)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
