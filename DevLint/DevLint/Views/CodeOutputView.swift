import SwiftUI

struct CodeOutputView: View {
    @ObservedObject var viewModel: CodeEditorViewModel
    let themeManager: ThemeManager

    var body: some View {
        EditorSectionView(
            text: $viewModel.formattedCode,
            isEditable: false,
            themeManager: themeManager,
            lineNumbers: $viewModel.formattedLineNumbers
        )
    }
}
