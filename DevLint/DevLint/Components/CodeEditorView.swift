import AppKit
import SwiftUI

struct CodeEditorView: NSViewRepresentable {
    @Binding var text: String
    @ObservedObject var themeManager: ThemeManager
    var isEditable: Bool = true

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = true
        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true

        let ruler = LineNumberRulerView(scrollView: scrollView)
        scrollView.verticalRulerView = ruler
        scrollView.hasVerticalRuler = true
        scrollView.rulersVisible = true

        let textView = NSTextView(frame: scrollView.contentView.bounds)
        textView.string = text
        textView.delegate = context.coordinator
        textView.isEditable = isEditable
        textView.isSelectable = true
        textView.isRichText = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        textView.textContainerInset = NSSize(width: 10, height: 8)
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
        scrollView.contentView.postsBoundsChangedNotifications = true

        context.coordinator.rulerView = ruler
        context.coordinator.boundsObserver = NotificationCenter.default.addObserver(
            forName: NSView.boundsDidChangeNotification,
            object: scrollView.contentView,
            queue: .main
        ) { [weak ruler] _ in
            ruler?.needsDisplay = true
        }

        applyTheme(to: textView, scrollView: scrollView)
        context.coordinator.scheduleHighlight(for: textView, theme: themeManager.currentTheme)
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

        applyTheme(to: textView, scrollView: scrollView)
        context.coordinator.scheduleHighlight(for: textView, theme: themeManager.currentTheme)
    }

    private func applyTheme(to textView: NSTextView, scrollView: NSScrollView) {
        let theme = themeManager.currentTheme
        textView.backgroundColor = theme.backgroundColor
        textView.textColor = theme.primaryColor
        textView.insertionPointColor = theme.primaryColor
        textView.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        scrollView.backgroundColor = theme.backgroundColor
        scrollView.verticalRulerView?.needsDisplay = true
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: CodeEditorView
        fileprivate weak var rulerView: LineNumberRulerView?
        var boundsObserver: NSObjectProtocol?
        private var highlightRequestID = UUID()
        private var lastHighlightedText: String?
        private var lastThemeName: String?

        init(_ parent: CodeEditorView) {
            self.parent = parent
        }

        deinit {
            if let boundsObserver {
                NotificationCenter.default.removeObserver(boundsObserver)
            }
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
            rulerView?.needsDisplay = true
            lastHighlightedText = nil
        }

        func scheduleHighlight(for textView: NSTextView, theme: ThemeModel) {
            let source = textView.string
            guard source != lastHighlightedText || theme.name != lastThemeName else { return }

            lastHighlightedText = source
            lastThemeName = theme.name
            let requestID = UUID()
            highlightRequestID = requestID

            DispatchQueue.global(qos: .userInitiated).async {
                let result = NSMutableAttributedString(string: source)
                SyntaxHighlighter.highlight(result, using: theme)

                DispatchQueue.main.async { [weak self, weak textView] in
                    guard let self,
                          let textView,
                          self.highlightRequestID == requestID,
                          textView.string == source,
                          let storage = textView.textStorage else { return }

                    let selection = textView.selectedRange()
                    storage.beginEditing()
                    result.enumerateAttributes(
                        in: NSRange(location: 0, length: result.length)
                    ) { attributes, range, _ in
                        storage.setAttributes(attributes, range: range)
                    }
                    storage.endEditing()

                    let length = (textView.string as NSString).length
                    let location = min(selection.location, length)
                    let safeLength = min(selection.length, length - location)
                    textView.setSelectedRange(
                        NSRange(location: location, length: safeLength)
                    )
                    self.rulerView?.needsDisplay = true
                }
            }
        }
    }
}

private final class LineNumberRulerView: NSRulerView {
    override var isFlipped: Bool { true }

    init(scrollView: NSScrollView) {
        super.init(scrollView: scrollView, orientation: .verticalRuler)
        ruleThickness = 44
    }

    @available(*, unavailable)
    required init(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func drawHashMarksAndLabels(in _: NSRect) {
        guard let textView = clientView as? NSTextView,
              let layoutManager = textView.layoutManager,
              let textContainer = textView.textContainer else { return }

        NSColor.controlBackgroundColor.setFill()
        bounds.fill()

        NSColor.separatorColor.withAlphaComponent(0.45).setFill()
        NSRect(x: bounds.maxX - 1, y: bounds.minY, width: 1, height: bounds.height).fill()

        let visibleGlyphs = layoutManager.glyphRange(
            forBoundingRect: textView.visibleRect,
            in: textContainer
        )
        let source = textView.string as NSString
        let gutterWidth = ruleThickness
        let font = NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.secondaryLabelColor,
        ]
        var drawnLines = Set<Int>()

        layoutManager.enumerateLineFragments(forGlyphRange: visibleGlyphs) {
            lineRect, _, _, glyphRange, _ in
            let characterRange = layoutManager.characterRange(
                forGlyphRange: glyphRange,
                actualGlyphRange: nil
            )
            let location = min(characterRange.location, source.length)
            let lineNumber = source.substring(to: location).reduce(into: 1) {
                if $1 == "\n" { $0 += 1 }
            }

            guard drawnLines.insert(lineNumber).inserted else { return }

            let label = String(lineNumber) as NSString
            let labelSize = label.size(withAttributes: attributes)
            let y = lineRect.minY + textView.textContainerOrigin.y
                + (lineRect.height - labelSize.height) / 2
            label.draw(
                at: NSPoint(x: gutterWidth - labelSize.width - 9, y: y),
                withAttributes: attributes
            )
        }
    }
}
