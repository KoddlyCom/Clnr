import Foundation

class TextCleaner: ObservableObject {
    static let shared = TextCleaner()
    
    private init() {}
    
    func cleanText(_ text: String, forceCompleteClean: Bool = false) -> String {
        var cleanedText = text
        
        DebugLogger.log("🧹 Starting text cleaning...")
        DebugLogger.log("📝 Original text length: \(text.count)")
        
        let originalText = cleanedText
        cleanedText = removeHTMLTags(from: cleanedText, forceComplete: forceCompleteClean)
        if cleanedText != originalText {
            DebugLogger.log("✂️ HTML tags removed")
        }
        
        let beforeTracking = cleanedText
        cleanedText = removeTrackingParameters(from: cleanedText)
        if cleanedText != beforeTracking {
            DebugLogger.log("🔗 Tracking parameters removed")
        }
        
        cleanedText = removeLeadingWhitespace(from: cleanedText)
        cleanedText = fixLineBreaks(in: cleanedText)
        cleanedText = normalizeNewlines(in: cleanedText)
        cleanedText = removeTrailingNewlines(from: cleanedText)
        cleanedText = decodeHTMLEntities(in: cleanedText)
        
        DebugLogger.log("✅ Cleaning complete. Final length: \(cleanedText.count)")
        
        return cleanedText
    }
    
    private func removeHTMLTags(from text: String, forceComplete: Bool = false) -> String {
        // If forced complete cleaning, always remove all HTML
        if forceComplete {
            DebugLogger.log("🔥 Force complete HTML cleaning (⌘C+C shortcut)")
            return removeAllHTMLTags(from: text)
        }
        
        let keepBasicHTML = UserDefaults.standard.bool(forKey: "keepBasicHTML")
        
        if keepBasicHTML {
            return removeAdvancedHTMLTags(from: text)
        } else {
            return removeAllHTMLTags(from: text)
        }
    }
    
    private func removeAllHTMLTags(from text: String) -> String {
        var cleanedText = text
        
        DebugLogger.log("🏷️ Removing all HTML tags and styles...")
        
        // Remove script blocks
        let scriptPattern = "<script[^>]*>.*?</script>"
        cleanedText = cleanedText.replacingOccurrences(
            of: scriptPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove style blocks
        let stylePattern = "<style[^>]*>.*?</style>"
        cleanedText = cleanedText.replacingOccurrences(
            of: stylePattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove inline styles (style="..." attributes)
        let inlineStylePattern = "\\s+style\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: inlineStylePattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove class attributes (class="..." attributes)
        let classPattern = "\\s+class\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: classPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove id attributes (id="..." attributes)
        let idPattern = "\\s+id\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: idPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove data- attributes (data-*="..." attributes)
        let dataPattern = "\\s+data-[^=]*\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: dataPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove onclick and other event handlers
        let eventPattern = "\\s+on[a-z]+\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: eventPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove code tags but keep content (code, pre, kbd, samp)
        let codeTagPattern = "<(code|pre|kbd|samp)[^>]*>"
        cleanedText = cleanedText.replacingOccurrences(
            of: codeTagPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        let codeCloseTagPattern = "</(code|pre|kbd|samp)>"
        cleanedText = cleanedText.replacingOccurrences(
            of: codeCloseTagPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove all remaining HTML tags
        let htmlTagPattern = "<[^>]+>"
        cleanedText = cleanedText.replacingOccurrences(
            of: htmlTagPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove CSS properties that might remain as text
        let cssPropertiesPattern = "(font-family|font-size|font-weight|color|background|margin|padding|border|width|height|display|position|top|left|right|bottom|z-index|opacity|text-align|text-decoration|line-height|letter-spacing)\\s*:\\s*[^;\\n]*;?"
        cleanedText = cleanedText.replacingOccurrences(
            of: cssPropertiesPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove bullet points and list formatting
        let lines = cleanedText.components(separatedBy: .newlines)
        let cleanedLines = lines.map { line in
            var cleanedLine = line
            // Remove bullet points
            cleanedLine = cleanedLine.replacingOccurrences(of: "^\\s*[•·‣▪▫‣⁃]\\s*", with: "", options: .regularExpression)
            cleanedLine = cleanedLine.replacingOccurrences(of: "^\\s*[\\*\\-\\+]\\s+", with: "", options: .regularExpression)
            cleanedLine = cleanedLine.replacingOccurrences(of: "^\\s*\\d+\\.\\s*", with: "", options: .regularExpression)
            cleanedLine = cleanedLine.replacingOccurrences(of: "^\\s*[a-zA-Z]\\.\\s*", with: "", options: .regularExpression)
            return cleanedLine
        }
        cleanedText = cleanedLines.joined(separator: "\n")
        
        // Remove excessive whitespace and normalize spacing
        cleanedText = cleanedText.replacingOccurrences(of: "\\s{3,}", with: "  ", options: .regularExpression)
        cleanedText = cleanedText.replacingOccurrences(of: "\\t+", with: " ", options: .regularExpression)
        
        // Remove zero-width spaces and other invisible characters
        cleanedText = cleanedText.replacingOccurrences(of: "[\\u200B\\u200C\\u200D\\u2060\\uFEFF]", with: "", options: .regularExpression)
        
        DebugLogger.log("🧽 Advanced HTML and style cleaning complete")
        
        return cleanedText
    }
    
    private func removeAdvancedHTMLTags(from text: String) -> String {
        var cleanedText = text
        
        let allowedTags = ["h2", "ul", "ol", "li", "strong", "b", "em", "i", "a", "p", "br"]
        
        // Remove script blocks
        let scriptPattern = "<script[^>]*>.*?</script>"
        cleanedText = cleanedText.replacingOccurrences(
            of: scriptPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove style blocks
        let stylePattern = "<style[^>]*>.*?</style>"
        cleanedText = cleanedText.replacingOccurrences(
            of: stylePattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove code tags but keep content (code, pre, kbd, samp)
        let codeTagPattern = "<(code|pre|kbd|samp)[^>]*>"
        cleanedText = cleanedText.replacingOccurrences(
            of: codeTagPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        let codeCloseTagPattern = "</(code|pre|kbd|samp)>"
        cleanedText = cleanedText.replacingOccurrences(
            of: codeCloseTagPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove inline styles and attributes from remaining tags
        let inlineStylePattern = "\\s+style\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: inlineStylePattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove class attributes
        let classPattern = "\\s+class\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: classPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove id attributes
        let idPattern = "\\s+id\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: idPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove other attributes (data-*, onclick, etc.)
        let otherAttrPattern = "\\s+(data-|on)[^=]*\\s*=\\s*[\"'][^\"']*[\"']"
        cleanedText = cleanedText.replacingOccurrences(
            of: otherAttrPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        // Remove all tags except allowed ones
        let tagPattern = "</?(?!" + allowedTags.joined(separator: "|") + ")[^>]+>"
        cleanedText = cleanedText.replacingOccurrences(
            of: tagPattern,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        
        return cleanedText
    }
    
    private func removeTrackingParameters(from text: String) -> String {
        let trackingParams = [
            "utm_source", "utm_medium", "utm_campaign", "utm_term", "utm_content",
            "fbclid", "gclid", "msclkid", "mc_cid", "mc_eid", "_ga", "ref"
        ]
        
        var cleanedText = text
        
        for param in trackingParams {
            let patterns = [
                "\\?" + param + "=[^&\\s]*&?",
                "&" + param + "=[^&\\s]*"
            ]
            
            for pattern in patterns {
                cleanedText = cleanedText.replacingOccurrences(
                    of: pattern,
                    with: "",
                    options: .regularExpression
                )
            }
        }
        
        cleanedText = cleanedText.replacingOccurrences(of: "\\?&", with: "?", options: .regularExpression)
        cleanedText = cleanedText.replacingOccurrences(of: "\\?$", with: "", options: .regularExpression)
        cleanedText = cleanedText.replacingOccurrences(of: "&$", with: "", options: .regularExpression)
        
        return cleanedText
    }
    
    private func removeLeadingWhitespace(from text: String) -> String {
        guard UserDefaults.standard.bool(forKey: "removeLeadingWhitespace") else { return text }
        
        let lines = text.components(separatedBy: .newlines)
        let trimmedLines = lines.map { line in
            return line.replacingOccurrences(of: "^[ \\t]+", with: "", options: .regularExpression)
        }
        return trimmedLines.joined(separator: "\n")
    }
    
    private func fixLineBreaks(in text: String) -> String {
        guard UserDefaults.standard.bool(forKey: "fixLineBreaks") else { return text }
        
        let pattern = "([^.!?;:\\n])\\n([a-z])"
        return text.replacingOccurrences(
            of: pattern,
            with: "$1 $2",
            options: .regularExpression
        )
    }
    
    private func normalizeNewlines(in text: String) -> String {
        guard UserDefaults.standard.bool(forKey: "normalizeNewlines") else { return text }
        
        return text.replacingOccurrences(
            of: "\\n{3,}",
            with: "\n\n",
            options: .regularExpression
        )
    }
    
    private func removeTrailingNewlines(from text: String) -> String {
        guard UserDefaults.standard.bool(forKey: "removeTrailingNewlines") else { return text }
        
        return text.replacingOccurrences(
            of: "\\s*$",
            with: "",
            options: .regularExpression
        )
    }
    
    private func decodeHTMLEntities(in text: String) -> String {
        let entities = [
            "&nbsp;": " ",
            "&lt;": "<",
            "&gt;": ">",
            "&amp;": "&",
            "&quot;": "\"",
            "&apos;": "'",
            "&hellip;": "…",
            "&#39;": "'",
            "&#34;": "\""
        ]
        
        var decodedText = text
        for (entity, replacement) in entities {
            decodedText = decodedText.replacingOccurrences(of: entity, with: replacement)
        }
        
        let numericPattern = "&#(\\d+);"
        decodedText = decodedText.replacingOccurrences(of: numericPattern, with: "", options: .regularExpression)
        
        return decodedText
    }
}