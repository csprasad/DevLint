import SwiftUI

struct CodeInputView: View {
    @ObservedObject var viewModel: CodeEditorViewModel
    let themeManager: ThemeManager

    var body: some View {
        EditorSectionView(
            text: $viewModel.inputCode,
            isEditable: true,
            themeManager: themeManager
        )
        .onChange(of: viewModel.inputCode) { _ in
            viewModel.updateLineNumbers()
        }
    }
}
