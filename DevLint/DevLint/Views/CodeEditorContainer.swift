import SwiftUI

struct CodeEditorContainer: View {
    @StateObject private var viewModel = CodeEditorViewModel()
    @ObservedObject private var themeManager: ThemeManager
    @State private var isFormatting = false

    init(themeManager: ThemeManager) {
        self.themeManager = themeManager
    }

    var body: some View {
        VStack(spacing: 0) {
            CustomToolbar(
                themeManager: themeManager,
                viewModel: viewModel,
                isFormatting: $isFormatting
            )
            .frame(height: 48)
            .padding(.horizontal, 8)
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            HStack(spacing: 1) {
                CodeInputView(viewModel: viewModel, themeManager: themeManager)
                CodeOutputView(viewModel: viewModel, themeManager: themeManager)
            }

            if let error = viewModel.formattingError {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            } else if viewModel.hasCopiedOutput {
                Label("Formatted code copied", systemImage: "checkmark.circle.fill")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("DevLint")
                    .font(.headline)
            }
            ToolbarItem(placement: .automatic) {
                Button {
                    NSApp.orderFrontStandardAboutPanel()
                } label: {
                    Image(systemName: "info.circle")
                }
                .help("About DevLint")
            }
        }
    }
}
