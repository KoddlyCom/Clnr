import SwiftUI
import AppKit

struct AttributedTextEditor: NSViewRepresentable {
    @Binding var text: String
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        let textView = NSTextView()
        
        textView.isEditable = true
        textView.isSelectable = true
        textView.allowsUndo = true
        textView.font = NSFont.monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        textView.textContainer?.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.heightTracksTextView = false
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        
        scrollView.documentView = textView
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        
        // Set up text change notification
        NotificationCenter.default.addObserver(
            forName: NSText.didChangeNotification,
            object: textView,
            queue: .main
        ) { _ in
            self.text = textView.string
        }
        
        return scrollView
    }
    
    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }
        
        // Only update if text actually changed (to avoid cursor position issues)
        if textView.string != text {
            let selectedRange = textView.selectedRange()
            let attributedString = parseHTMLToAttributedString(text)
            textView.textStorage?.setAttributedString(attributedString)
            
            // Restore cursor position if possible
            if selectedRange.location <= attributedString.length {
                textView.setSelectedRange(selectedRange)
            }
        }
    }
    
    private func parseHTMLToAttributedString(_ html: String) -> NSAttributedString {
        // Try to parse as HTML first (if it contains HTML tags)
        if html.contains("<") && html.contains(">") {
            if let htmlData = html.data(using: .utf8),
               let attributedString = try? NSAttributedString(
                data: htmlData,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
               ) {
                let mutableString = NSMutableAttributedString(attributedString: attributedString)
                // Ensure monospaced font while preserving other attributes
                let fullRange = NSRange(location: 0, length: mutableString.length)
                mutableString.enumerateAttribute(.font, in: fullRange, options: []) { font, range, _ in
                    if let currentFont = font as? NSFont {
                        // Get font weight from descriptor
                        let weight = currentFont.fontDescriptor.getWeight()
                        let newFont = NSFont.monospacedSystemFont(ofSize: currentFont.pointSize, weight: weight)
                        mutableString.addAttribute(.font, value: newFont, range: range)
                    } else {
                        mutableString.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular), range: range)
                    }
                }
                return mutableString
            }
        }
        
        // Fallback: Plain text with monospaced font
        let attributedString = NSMutableAttributedString(string: html)
        let fullRange = NSRange(location: 0, length: html.utf16.count)
        attributedString.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular), range: fullRange)
        return attributedString
    }
}

extension NSFont {
    func withSymbolicTraits(_ traits: NSFontDescriptor.SymbolicTraits) -> NSFont {
        var descriptor = fontDescriptor
        var symbolicTraits = descriptor.symbolicTraits
        symbolicTraits.insert(traits)
        descriptor = descriptor.withSymbolicTraits(symbolicTraits)
        return NSFont(descriptor: descriptor, size: pointSize) ?? self
    }
}

extension NSFontDescriptor {
    func getWeight() -> NSFont.Weight {
        if let traits = object(forKey: .traits) as? [NSFontDescriptor.TraitKey: Any],
           let weightValue = traits[.weight] as? NSNumber {
            // Font weight is typically between -1.0 and 1.0, but we need to convert to NSFont.Weight
            let weightFloat = weightValue.floatValue
            // Map to NSFont.Weight (0.0 = ultraLight, 0.5 = regular, 1.0 = black)
            if weightFloat <= -0.4 {
                return .ultraLight
            } else if weightFloat <= -0.2 {
                return .thin
            } else if weightFloat <= 0.0 {
                return .light
            } else if weightFloat <= 0.2 {
                return .regular
            } else if weightFloat <= 0.4 {
                return .medium
            } else if weightFloat <= 0.6 {
                return .semibold
            } else if weightFloat <= 0.8 {
                return .bold
            } else if weightFloat <= 0.9 {
                return .heavy
            } else {
                return .black
            }
        }
        return .regular
    }
}

