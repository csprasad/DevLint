import SwiftUI

struct CodeEditorContainer: View {
    @StateObject private var viewModel = CodeEditorViewModel()
    @ObservedObject var themeManager: ThemeManager

    var body: some View {
        VStack(spacing: 0) {
            CustomToolbar(
                themeManager: themeManager,
                viewModel: viewModel
            )
            .frame(height: 48)
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            HStack(spacing: 0) {
                editorPane(
                    title: viewModel.sourceFileName
                        .map { "SOURCE · \($0.uppercased())" } ?? "SOURCE",
                    lineCount: viewModel.sourceLineCount
                ) {
                    CodeInputView(
                        viewModel: viewModel,
                        themeManager: themeManager
                    )
                }

                Divider()

                editorPane(
                    title: "FORMATTED",
                    lineCount: viewModel.formattedLineCount
                ) {
                    CodeOutputView(
                        viewModel: viewModel,
                        themeManager: themeManager
                    )
                }
            }
            .background(Color(themeManager.currentTheme.backgroundColor))

            Divider()

            HStack(spacing: 8) {
                Circle()
                    .fill(viewModel.formattingError == nil ? Color.green : Color.red)
                    .frame(width: 7, height: 7)

                Text(viewModel.formattingError ?? viewModel.statusMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(viewModel.formattingError == nil ? Color.secondary : Color.red)
                    .lineLimit(1)
                    .textSelection(.enabled)

                Spacer()

                Text("SwiftFormat")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .frame(height: 30)
            .background(Color(NSColor.windowBackgroundColor))
        }
        .background(Color(themeManager.currentTheme.backgroundColor))
    }

    private func editorPane<Content: View>(
        title: String,
        lineCount: Int,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.1)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Spacer(minLength: 8)

                Text("\(lineCount) lines")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .frame(height: 34)
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
