import AppKit
import SwiftUI

struct CodeEditorView: NSViewRepresentable {
    @Binding var text: String
    @ObservedObject var themeManager: ThemeManager
    var isEditable = true

    func makeNSView(context: Context) -> NSTextView {
        let textView = NSTextView()
        textView.string = text
        textView.isEditable = isEditable
        textView.isSelectable = true
        textView.delegate = context.coordinator
        textView.usesFindBar = true
        textView.isRichText = false
        textView.allowsUndo = true
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textContainerInset = NSSize(width: 8, height: 8)
        optimizeTextView(textView)
        updateTheme(for: textView)
        return textView
    }

    func updateNSView(_ textView: NSTextView, context: Context) {
        let selectedRange = textView.selectedRange()
        textView.isEditable = isEditable

        if textView.string != text {
            textView.string = text
        }

        updateTheme(for: textView)
        asyncSyntaxHighlight(textView, coordinator: context.coordinator)

        let safeLocation = min(selectedRange.location, (textView.string as NSString).length)
        let safeLength = min(selectedRange.length, (textView.string as NSString).length - safeLocation)
        textView.setSelectedRange(NSRange(location: safeLocation, length: safeLength))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: CodeEditorView
        var highlightRequestID = UUID()

        init(_ parent: CodeEditorView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }

    private func optimizeTextView(_ textView: NSTextView) {
        textView.layoutManager?.allowsNonContiguousLayout = true
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = true
        textView.autoresizingMask = [.width, .height]
        textView.textContainer?.heightTracksTextView = false
        textView.textContainer?.containerSize = CGSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.textContainer?.widthTracksTextView = false
        textView.textContainer?.lineBreakMode = .byClipping
    }

    private func asyncSyntaxHighlight(_ textView: NSTextView, coordinator: Coordinator) {
        guard let textStorage = textView.textStorage else { return }

        let source = textView.string
        let theme = themeManager.currentTheme
        let requestID = UUID()
        coordinator.highlightRequestID = requestID

        DispatchQueue.global(qos: .userInitiated).async {
            let result = NSMutableAttributedString(string: source)
            SyntaxHighlighter.highlight(result, using: theme)

            DispatchQueue.main.async {
                guard coordinator.highlightRequestID == requestID,
                      textView.string == source else { return }

                let selection = textView.selectedRange()
                textStorage.beginEditing()
                result.enumerateAttributes(
                    in: NSRange(location: 0, length: result.length)
                ) { attributes, range, _ in
                    textStorage.setAttributes(attributes, range: range)
                }
                textStorage.endEditing()

                let safeLocation = min(selection.location, (textView.string as NSString).length)
                let safeLength = min(selection.length, (textView.string as NSString).length - safeLocation)
                textView.setSelectedRange(NSRange(location: safeLocation, length: safeLength))
            }
        }
    }

    private func updateTheme(for textView: NSTextView) {
        let theme = themeManager.currentTheme
        textView.backgroundColor = theme.backgroundColor
        textView.textColor = theme.primaryColor
        textView.insertionPointColor = theme.primaryColor
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
    }
}
