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
        HStack(spacing: 12) {
            Text("Source")
                .font(.headline)

            Spacer(minLength: 8)

            Picker("Theme", selection: selectedTheme) {
                ForEach(themeManager.availableThemes) { theme in
                    Text(theme.name).tag(theme)
                }
            }
            .frame(width: 150)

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

            Spacer(minLength: 8)

            Text("Formatted output")
                .font(.headline)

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
