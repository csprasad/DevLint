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
                editorPane(title: "SOURCE", subtitle: sourceSubtitle) {
                    CodeInputView(viewModel: viewModel, themeManager: themeManager)
                }

                editorPane(title: "FORMATTED", subtitle: outputSubtitle) {
                    CodeOutputView(viewModel: viewModel, themeManager: themeManager)
                }
            }
            .background(Color(NSColor.separatorColor).opacity(0.25))

            Divider()

            HStack(spacing: 8) {
                Circle()
                    .fill(viewModel.formattingError == nil ? Color.green : Color.red)
                    .frame(width: 7, height: 7)

                Text(viewModel.formattingError ?? viewModel.statusMessage ?? "Ready")
                    .font(.system(size: 12))
                    .foregroundColor(viewModel.formattingError == nil ? .secondary : .red)
                    .lineLimit(1)

                Spacer()

                Text("SwiftFormat")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .frame(height: 30)
            .background(Color(NSColor.windowBackgroundColor))
        }
        .overlay(alignment: .top) {
            Text("DevLint")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
                .padding(.top, 9)
                .allowsHitTesting(false)
        }
        .toolbar {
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

    private var sourceSubtitle: String {
        "\(viewModel.lineNumbers.count) lines"
    }

    private var outputSubtitle: String {
        viewModel.formattedCode.isEmpty ? "Not formatted yet" : "\(viewModel.formattedLineNumbers.count) lines"
    }

    private func editorPane<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .tracking(1.1)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(subtitle)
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
        .background(Color(themeManager.currentTheme.backgroundColor))
    }
}
