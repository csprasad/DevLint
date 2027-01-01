import SwiftUI

struct CodeOutputView: View {
    @ObservedObject var viewModel: CodeEditorViewModel
    let themeManager: ThemeManager

    var body: some View {
        ZStack {
            EditorSectionView(
                text: .constant(viewModel.formattedCode),
                isEditable: false,
                themeManager: themeManager
            )

            if viewModel.formattedCode.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "text.alignleft")
                        .font(.system(size: 24))
                        .foregroundStyle(.tertiary)
                    Text("Formatted output will appear here")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                    Text("Paste or open Swift code, then select Format")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                }
                .allowsHitTesting(false)
            }
        }
    }
}
