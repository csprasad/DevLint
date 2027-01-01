import SwiftUI

struct EditorSectionView: View {
    @Binding var text: String
    let isEditable: Bool
    let themeManager: ThemeManager
    @Binding var lineNumbers: [Int]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView([.vertical, .horizontal]) {
                HStack(alignment: .top, spacing: 0) {
                    LineNumbersView(lineNumbers: $lineNumbers, themeManager: themeManager)
                    CodeEditorView(
                        text: $text,
                        themeManager: themeManager,
                        isEditable: isEditable
                    )
                    .frame(maxWidth: .infinity, minHeight: 400, alignment: .leading)
                }
            }
        }
        .background(Color(themeManager.currentTheme.backgroundColor))
    }
}
