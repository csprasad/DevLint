import AppKit

enum SyntaxHighlighter {
    static func highlight(_ attributedString: NSMutableAttributedString, using theme: ThemeModel) {
        let source = attributedString.string
        let fullRange = NSRange(location: 0, length: (source as NSString).length)
        guard fullRange.length > 0 else { return }

        attributedString.addAttributes(
            [
                .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .regular),
                .foregroundColor: theme.primaryColor,
            ],
            range: fullRange
        )

        var protectedRanges: [NSRange] = []

        let stringPatterns = [
            "\"\"\"[\\s\\S]*?\"\"\"",
            "[#]+\"(?:\\\\.|[^\"\\\\])*\"[#]+",
            "\"(?:\\\\.|[^\"\\\\])*\"",
        ]

        for pattern in stringPatterns {
            for match in matches(pattern, in: source, range: fullRange) {
                let range = match.range
                attributedString.addAttribute(
                    .foregroundColor,
                    value: theme.stringColor,
                    range: range
                )
                protectedRanges.append(range)
            }
        }

        let commentPattern = "//[^\\n]*|/\\*[\\s\\S]*?\\*/"
        for match in matches(commentPattern, in: source, range: fullRange) {
            let range = match.range
            guard !overlaps(range, protectedRanges) else { continue }
            attributedString.addAttribute(.foregroundColor, value: theme.commentColor, range: range)
            protectedRanges.append(range)
        }

        let tokenPatterns: [(String, NSColor)] = [
            (
                "\\b(import|struct|class|enum|protocol|extension|actor|let|var|func|return|if|else|guard|while|for|in|switch|case|break|continue|defer|do|try|catch|throw|async|await|throws|some|any|self|Self)\\b",
                theme.keywordColor
            ),
            (
                "\\b(Int|Int8|Int16|Int32|Int64|UInt|Double|Float|String|Bool|Array|Dictionary|Set|Optional|Void|Any|Never)\\b",
                theme.typeColor
            ),
            ("\\b(true|false|nil)\\b", theme.booleanColor),
            ("\\b\\d+(?:\\.\\d+)?\\b", theme.numberColor),
            ("[+\\-*/%=&|<>!~^]+", theme.operatorColor),
            ("@[A-Za-z_][A-Za-z0-9_]*", theme.attributeColor),
            ("[{}\\[\\](),;:]", theme.punctuationColor),
        ]

        for (pattern, color) in tokenPatterns {
            for match in matches(pattern, in: source, range: fullRange) {
                guard !overlaps(match.range, protectedRanges) else { continue }
                attributedString.addAttribute(.foregroundColor, value: color, range: match.range)
            }
        }

        let functionPattern = "\\b([A-Za-z_][A-Za-z0-9_]*)\\s*(?=\\()"
        for match in matches(functionPattern, in: source, range: fullRange) {
            let range = match.range(at: 1)
            guard range.location != NSNotFound, !overlaps(range, protectedRanges) else { continue }
            attributedString.addAttribute(
                .foregroundColor,
                value: theme.functionColor,
                range: range
            )
        }

        let declarationPattern = "\\b(struct|class|enum|protocol|actor)\\s+([A-Za-z_][A-Za-z0-9_]*)"
        for match in matches(declarationPattern, in: source, range: fullRange) {
            let range = match.range(at: 2)
            guard range.location != NSNotFound, !overlaps(range, protectedRanges) else { continue }
            attributedString.addAttribute(.foregroundColor, value: theme.structColor, range: range)
        }

        let escapePattern = "\\\\(n|t|r|0|u\\{[0-9A-Fa-f]+\\})"
        for match in matches(escapePattern, in: source, range: fullRange) {
            guard protectedRanges
                .contains(where: { NSIntersectionRange($0, match.range).length > 0 })
            else {
                continue
            }
            attributedString.addAttribute(
                .foregroundColor,
                value: theme.escapeColor,
                range: match.range
            )
        }
    }

    private static func matches(
        _ pattern: String,
        in source: String,
        range: NSRange
    ) -> [NSTextCheckingResult] {
        guard let regex = try? NSRegularExpression(
            pattern: pattern,
            options: [.dotMatchesLineSeparators]
        ) else {
            return []
        }
        return regex.matches(in: source, range: range)
    }

    private static func overlaps(_ range: NSRange, _ protectedRanges: [NSRange]) -> Bool {
        protectedRanges.contains {
            NSIntersectionRange($0, range).length > 0
        }
    }
}
