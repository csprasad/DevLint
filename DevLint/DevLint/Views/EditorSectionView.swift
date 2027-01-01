import SwiftUI

struct EditorSectionView: View {
    @Binding var text: String
    let isEditable: Bool
    let themeManager: ThemeManager

    var body: some View {
        CodeEditorView(
            text: $text,
            themeManager: themeManager,
            isEditable: isEditable
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(themeManager.currentTheme.backgroundColor))
    }
}
