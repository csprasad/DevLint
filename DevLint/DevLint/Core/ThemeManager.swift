import AppKit
import SwiftUI

@MainActor
final class ThemeManager: ObservableObject {
    @Published private(set) var currentTheme: ThemeModel
    @AppStorage("selectedThemeName") private var selectedThemeName = "Default"
    @AppStorage("isDarkMode") var isDarkMode = false {
        didSet {
            setTheme(name: isDarkMode ? "Dark" : "Default")
            applyAppearance()
        }
    }

    let availableThemes: [ThemeModel] = [
        ThemeModel(
            name: "Default",
            primaryColor: .black,
            backgroundColor: .white,
            font: .system(size: 14, weight: .regular, design: .monospaced),
            keywordColor: NSColor(hex: "#7089DA"),
            typeColor: NSColor(hex: "#C678DD"),
            operatorColor: NSColor(hex: "#F44747"),
            stringColor: NSColor(hex: "#387A3C"),
            numberColor: NSColor(hex: "#A65E22"),
            commentColor: NSColor(hex: "#737783"),
            booleanColor: NSColor(hex: "#287D88"),
            functionColor: NSColor(hex: "#9A6B16"),
            enumColor: NSColor(hex: "#A65E22"),
            structColor: NSColor(hex: "#9B45A8"),
            attributeColor: NSColor(hex: "#A13EAA"),
            preprocessorColor: NSColor(hex: "#B83D45"),
            escapeColor: NSColor(hex: "#A65E22"),
            punctuationColor: NSColor(hex: "#626A78")
        ),
        ThemeModel(
            name: "Dark",
            primaryColor: NSColor(hex: "#D9D9D9"),
            backgroundColor: NSColor(hex: "#1D1F21"),
            font: .system(size: 14, weight: .regular, design: .monospaced),
            keywordColor: NSColor(hex: "#C678DD"),
            typeColor: NSColor(hex: "#56B6C2"),
            operatorColor: NSColor(hex: "#E06C75"),
            stringColor: NSColor(hex: "#98C379"),
            numberColor: NSColor(hex: "#D19A66"),
            commentColor: NSColor(hex: "#89919E"),
            booleanColor: NSColor(hex: "#56B6C2"),
            functionColor: NSColor(hex: "#61AFEF"),
            enumColor: NSColor(hex: "#56B6C2"),
            structColor: NSColor(hex: "#D19A66"),
            attributeColor: NSColor(hex: "#C678DD"),
            preprocessorColor: NSColor(hex: "#FF7B72"),
            escapeColor: NSColor(hex: "#D19A66"),
            punctuationColor: NSColor(hex: "#D9D9D9")
        ),
        ThemeModel(
            name: "Solarized",
            primaryColor: NSColor(hex: "#586E75"),
            backgroundColor: NSColor(hex: "#FDF6E3"),
            font: .system(size: 14, weight: .regular, design: .monospaced),
            keywordColor: NSColor(hex: "#268BD2"),
            typeColor: NSColor(hex: "#9A6B00"),
            operatorColor: NSColor(hex: "#DC322F"),
            stringColor: NSColor(hex: "#2AA198"),
            numberColor: NSColor(hex: "#D33682"),
            commentColor: NSColor(hex: "#657B83"),
            booleanColor: NSColor(hex: "#6C71C4"),
            functionColor: NSColor(hex: "#CB4B16"),
            enumColor: NSColor(hex: "#9A6B00"),
            structColor: NSColor(hex: "#6C71C4"),
            attributeColor: NSColor(hex: "#657B83"),
            preprocessorColor: NSColor(hex: "#D33682"),
            escapeColor: NSColor(hex: "#9A6B00"),
            punctuationColor: NSColor(hex: "#657B83")
        )
    ]

    init() {
        currentTheme = availableThemes[0]
        if let savedTheme = availableThemes.first(where: { $0.name == selectedThemeName }) {
            currentTheme = savedTheme
        } else {
            currentTheme = availableThemes[0]
            selectedThemeName = currentTheme.name
        }
        applyAppearance()
    }

    func setTheme(name: String) {
        guard let theme = availableThemes.first(where: { $0.name == name }) else { return }
        currentTheme = theme
        selectedThemeName = theme.name
    }

    func applyAppearance() {
        NSApp.appearance = NSAppearance(named: isDarkMode ? .darkAqua : .aqua)
    }
}
