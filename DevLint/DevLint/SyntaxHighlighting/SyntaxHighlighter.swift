import AppKit

enum SyntaxHighlighter {
    static func highlight(_ attributedString: NSMutableAttributedString, using theme: ThemeModel) {
        let source = attributedString.string
        let fullRange = NSRange(location: 0, length: (source as NSString).length)

        attributedString.addAttributes(
            [
                .font: NSFont.monospacedSystemFont(ofSize: 14, weight: .regular),
                .foregroundColor: theme.primaryColor
            ],
            range: fullRange
        )

        // Strings are protected first so comment markers inside string literals
        // are never mistaken for actual comments.
        let stringPatterns = [
            #""".*?"""#,
            #"#+"(?:\\.|[^"\\])*"#+"#,
            #""(?:\\.|[^"\\])*""#
        ]
        var protectedRanges: [NSRange] = []

        for pattern in stringPatterns {
            protectedRanges += apply(
                pattern: pattern,
                color: theme.stringColor,
                to: attributedString,
                excluding: protectedRanges
            )
        }

        let commentPatterns = [
            #"//[^\n]*"#,
            #"/\*[\s\S]*?\*/"#
        ]
        for pattern in commentPatterns {
            protectedRanges += apply(
                pattern: pattern,
                color: theme.commentColor,
                to: attributedString,
                excluding: protectedRanges
            )
        }

        let tokenPatterns: [(String, NSColor)] = [
            (#"@[A-Za-z_][A-Za-z0-9_]*"#, theme.attributeColor),
            (#"#[A-Za-z_][A-Za-z0-9_]*"#, theme.preprocessorColor),
            (#"\b(import|struct|class|let|var|func|return|if|else|guard|while|for|in|switch|case|default|break|continue|enum|protocol|extension|defer|do|try|catch|throw|where|as|is|some|any|async|await|throws|rethrows|actor|associatedtype|typealias|init|deinit|subscript|static|final|override|private|fileprivate|internal|public|open|mutating|nonmutating|nonisolated|lazy|weak|unowned|self|Self|super)\b"#, theme.keywordColor),
            (#"\b(Int|Double|Float|String|Bool|Array|Dictionary|Set|Optional|Void|Never|Any|Error|Result|Character|UInt|UInt8|UInt16|UInt32|UInt64|Int8|Int16|Int32|Int64)\b"#, theme.typeColor),
            (#"\b(true|false|nil)\b"#, theme.booleanColor),
            (#"\b[A-Za-z_][A-Za-z0-9_]*(?=\s*\()"#, theme.functionColor),
            (#"\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b"#, theme.numberColor),
            (#"[+\-*/%=&|<>!~^?]+"#, theme.operatorColor),
            (#"[{}\[\](),;:.]"#, theme.punctuationColor)
        ]

        for (pattern, color) in tokenPatterns {
            _ = apply(
                pattern: pattern,
                color: color,
                to: attributedString,
                excluding: protectedRanges
            )
        }

        _ = fullRange
    }

    @discardableResult
    private static func apply(
        pattern: String,
        color: NSColor,
        to attributedString: NSMutableAttributedString,
        excluding protectedRanges: [NSRange]
    ) -> [NSRange] {
        let source = attributedString.string
        let searchRange = NSRange(location: 0, length: (source as NSString).length)
        guard let regex = try? NSRegularExpression(
            pattern: pattern,
            options: [.dotMatchesLineSeparators]
        ) else { return [] }

        var appliedRanges: [NSRange] = []
        regex.enumerateMatches(in: source, range: searchRange) { match, _, _ in
            guard let range = match?.range else { return }
            let overlapsProtectedText = protectedRanges.contains { protected in
                NSIntersectionRange(range, protected).length > 0
            }
            guard !overlapsProtectedText else { return }
            attributedString.addAttribute(.foregroundColor, value: color, range: range)
            appliedRanges.append(range)
        }
        return appliedRanges
    }
}
