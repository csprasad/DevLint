import SwiftUI

struct CustomToolbar: View {
    @ObservedObject var themeManager: ThemeManager
    @ObservedObject var viewModel: CodeEditorViewModel
    @Binding var isFormatting: Bool

    private var selectedTheme: Binding<ThemeModel> {
        Binding(
            get: { themeManager.currentTheme },
            set: { themeManager.setTheme(name: $0.name) }
        )
    }

    var body: some View {
        HStack(spacing: 10) {
            ToolbarButton(icon: "folder", tooltip: "Open a Swift source file") {
                viewModel.openSourceFile()
            }

            Divider().frame(height: 20)

            Text("Source")
                .font(.headline)

            Spacer(minLength: 4)

            Picker("Theme", selection: selectedTheme) {
                ForEach(themeManager.availableThemes) { theme in
                    Text(theme.name).tag(theme)
                }
            }
            .frame(width: 145)

            ToolbarButton(
                icon: themeManager.isDarkMode ? "sun.max.fill" : "moon.fill",
                tooltip: "Toggle dark appearance"
            ) {
                themeManager.isDarkMode.toggle()
            }

            ToolbarButton(text: "Format", tooltip: "Format Swift source") {
                isFormatting = true
                viewModel.formatSwiftCode()
                isFormatting = false
            }

            if isFormatting {
                ProgressView().controlSize(.small)
            }

            Spacer(minLength: 4)

            Text("Formatted output")
                .font(.headline)

            ToolbarButton(icon: "square.and.arrow.down", tooltip: "Save formatted Swift file") {
                viewModel.saveFormattedOutput()
            }
            .disabled(viewModel.formattedCode.isEmpty)

            ToolbarButton(text: "Copy", tooltip: "Copy formatted output") {
                viewModel.copyToClipboard()
            }
            .disabled(viewModel.formattedCode.isEmpty)

            ToolbarButton(text: "Clear", tooltip: "Clear both editors") {
                viewModel.clear()
            }
        }
        .padding(.horizontal, 10)
    }
}
