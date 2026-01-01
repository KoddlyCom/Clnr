import Foundation

extension UserDefaults {
    
    enum Key: String, CaseIterable {
        case numberOfCopyActions = "numberOfCopyActions"
        case showNotification = "showNotification"
        case showMainWindowOnStart = "showMainWindowOnStart"
        case keepHistory = "keepHistory"
        case keepBasicHTML = "keepBasicHTML"
        case removeLeadingWhitespace = "removeLeadingWhitespace"
        case fixLineBreaks = "fixLineBreaks"
        case normalizeNewlines = "normalizeNewlines"
        case removeTrailingNewlines = "removeTrailingNewlines"
        case clipboardHistory = "clipboardHistory"
    }
    
    static func registerDefaults() {
        let defaults: [String: Any] = [
            Key.numberOfCopyActions.rawValue: 2,
            Key.showNotification.rawValue: true,
            Key.showMainWindowOnStart.rawValue: false,
            Key.keepHistory.rawValue: true,
            Key.keepBasicHTML.rawValue: false,
            Key.removeLeadingWhitespace.rawValue: true,
            Key.fixLineBreaks.rawValue: true,
            Key.normalizeNewlines.rawValue: true,
            Key.removeTrailingNewlines.rawValue: true
        ]
        
        UserDefaults.standard.register(defaults: defaults)
    }
    
    func reset() {
        Key.allCases.forEach { key in
            removeObject(forKey: key.rawValue)
        }
    }
}