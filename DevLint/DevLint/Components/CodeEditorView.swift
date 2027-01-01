import AppKit
import SwiftUI

struct CodeEditorView: NSViewRepresentable {
    @Binding var text: String
    @ObservedObject var themeManager: ThemeManager
    var isEditable = true

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true

        // Install the ruler before sizing the document view so the scroll view
        // reserves its gutter width before the text container is configured.
        let ruler = LineNumberRulerView(scrollView: scrollView)
        scrollView.verticalRulerView = ruler
        scrollView.hasVerticalRuler = true
        scrollView.rulersVisible = true

        let textView = NSTextView(frame: scrollView.contentView.bounds)
        textView.string = text
        textView.isEditable = isEditable
        textView.isSelectable = true
        textView.delegate = context.coordinator
        textView.usesFindBar = true
        textView.isRichText = false
        textView.allowsUndo = true
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textContainerInset = NSSize(width: 10, height: 10)
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.heightTracksTextView = false
        textView.textContainer?.containerSize = NSSize(
            width: scrollView.contentView.bounds.width,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.layoutManager?.allowsNonContiguousLayout = true

        scrollView.documentView = textView
        ruler.clientView = textView

        context.coordinator.rulerView = ruler
        updateTheme(for: textView, in: scrollView)
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self

        guard let textView = scrollView.documentView as? NSTextView else { return }
        textView.isEditable = isEditable

        if textView.string != text {
            textView.string = text
            context.coordinator.rulerView?.needsDisplay = true
        }

        updateTheme(for: textView, in: scrollView)
        asyncSyntaxHighlight(textView, coordinator: context.coordinator)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: CodeEditorView
        fileprivate weak var rulerView: LineNumberRulerView?
        var highlightRequestID = UUID()

        init(_ parent: CodeEditorView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
            rulerView?.needsDisplay = true
        }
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

                let stringLength = (textView.string as NSString).length
                let safeLocation = min(selection.location, stringLength)
                let safeLength = min(selection.length, stringLength - safeLocation)
                textView.setSelectedRange(
                    NSRange(location: safeLocation, length: safeLength)
                )
                coordinator.rulerView?.needsDisplay = true
            }
        }
    }

    private func updateTheme(for textView: NSTextView, in scrollView: NSScrollView) {
        let theme = themeManager.currentTheme
        textView.backgroundColor = theme.backgroundColor
        textView.textColor = theme.primaryColor
        textView.insertionPointColor = theme.primaryColor
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        scrollView.backgroundColor = theme.backgroundColor
        scrollView.verticalRulerView?.needsDisplay = true
    }
}

private final class LineNumberRulerView: NSRulerView {
    override var isFlipped: Bool { true }

    init(scrollView: NSScrollView) {
        super.init(scrollView: scrollView, orientation: .verticalRuler)
        ruleThickness = 40
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func drawHashMarksAndLabels(in rect: NSRect) {
        guard
            let textView = clientView as? NSTextView,
            let layoutManager = textView.layoutManager,
            let textContainer = textView.textContainer
        else { return }

        NSColor.textBackgroundColor.setFill()
        bounds.fill()
        NSColor.separatorColor.withAlphaComponent(0.35).setFill()
        NSRect(x: bounds.maxX - 1, y: bounds.minY, width: 1, height: bounds.height).fill()

        let visibleGlyphRange = layoutManager.glyphRange(
            forBoundingRect: textView.visibleRect,
            in: textContainer
        )
        let source = textView.string as NSString
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 11, weight: .regular),
            .foregroundColor: NSColor.secondaryLabelColor
        ]

        var previousCharacterLocation = 0
        var lineNumber = 1
        var lastDrawnLineNumber = 0

        layoutManager.enumerateLineFragments(forGlyphRange: visibleGlyphRange) {
            lineRect, _, _, glyphRange, _ in
            let characterRange = layoutManager.characterRange(
                forGlyphRange: glyphRange,
                actualGlyphRange: nil
            )
            let characterLocation = min(characterRange.location, source.length)

            if characterLocation >= previousCharacterLocation {
                let precedingText = source.substring(
                    with: NSRange(
                        location: previousCharacterLocation,
                        length: characterLocation - previousCharacterLocation
                    )
                )
                lineNumber += precedingText.reduce(into: 0) {
                    if $1 == "\n" { $0 += 1 }
                }
                previousCharacterLocation = characterLocation
            }

            // Wrapped visual fragments share one logical line number.
            guard lineNumber != lastDrawnLineNumber else { return }
            lastDrawnLineNumber = lineNumber

            let label = String(lineNumber) as NSString
            let size = label.size(withAttributes: attributes)
            let textOrigin = textView.textContainerOrigin
            let y = lineRect.minY + textOrigin.y + (lineRect.height - size.height) / 2
            let point = NSPoint(
                x: self.ruleThickness - size.width - 9,
                y: y
            )
            label.draw(at: point, withAttributes: attributes)
        }
    }
}
