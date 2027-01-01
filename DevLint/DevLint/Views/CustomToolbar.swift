import SwiftUI

struct CustomToolbar: View {
    @ObservedObject var themeManager: ThemeManager
    @ObservedObject var viewModel: CodeEditorViewModel

    var body: some View {
        HStack(spacing: 10) {
            Button {
                viewModel.openSourceFile()
            } label: {
                Image(systemName: "folder")
                    .frame(width: 24)
            }
            .help("Open Swift file")
            .accessibilityLabel("Open Swift file")
            .keyboardShortcut("o", modifiers: .command)

            Divider()
                .frame(height: 22)

            Text("Theme")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            Picker(
                "Theme",
                selection: Binding(
                    get: { themeManager.currentTheme.name },
                    set: { themeManager.setTheme(name: $0) }
                )
            ) {
                ForEach(themeManager.availableThemes) { theme in
                    Text(theme.name).tag(theme.name)
                }
            }
            .labelsHidden()
            .frame(width: 118)

            Button {
                themeManager.isDarkMode.toggle()
            } label: {
                Image(systemName: themeManager.isDarkMode ? "sun.max" : "moon")
                    .frame(width: 24)
            }
            .help("Toggle appearance")
            .accessibilityLabel("Toggle appearance")

            Button {
                viewModel.formatSwiftCode()
            } label: {
                HStack(spacing: 6) {
                    if viewModel.isFormatting {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Image(systemName: "wand.and.stars")
                    }
                    Text("Format")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isFormatting || viewModel.inputCode.isEmpty)
            .keyboardShortcut("r", modifiers: [.command, .shift])

            Spacer(minLength: 12)

            Button {
                viewModel.saveFormattedFile()
            } label: {
                Image(systemName: "square.and.arrow.down")
                    .frame(width: 24)
            }
            .help("Save formatted output")
            .accessibilityLabel("Save formatted output")
            .keyboardShortcut("s", modifiers: .command)
            .disabled(viewModel.formattedCode.isEmpty)

            Button("Copy") {
                viewModel.copyToClipboard()
            }
            .disabled(viewModel.formattedCode.isEmpty)
            .keyboardShortcut("c", modifiers: [.command, .shift])

            Button("Clear", role: .destructive) {
                viewModel.clear()
            }

            Button {
                NSApp.orderFrontStandardAboutPanel()
            } label: {
                Image(systemName: "info.circle")
                    .frame(width: 24)
            }
            .help("About DevLint")
            .accessibilityLabel("About DevLint")
        }
        .buttonStyle(.bordered)
        .controlSize(.regular)
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
