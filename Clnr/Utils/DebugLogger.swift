import Foundation

struct DebugLogger {
    #if DEBUG
    static let isEnabled = true
    #else
    static let isEnabled = false
    #endif
    
    static func log(_ message: String) {
        if isEnabled {
            print(message)
        }
    }
}

