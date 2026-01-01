import Foundation
import Cocoa

struct ClipboardItem: Codable, Identifiable {
    let id: UUID
    let text: String
    let timestamp: Date
    
    init(text: String, timestamp: Date) {
        self.id = UUID()
        self.text = text
        self.timestamp = timestamp
    }
    
    var preview: String {
        let lines = text.components(separatedBy: .newlines)
        let previewLines = Array(lines.prefix(3))
        let preview = previewLines.joined(separator: "\n")
        return preview.count > 150 ? String(preview.prefix(150)) + "..." : preview
    }
    
    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

class ClipboardManager: ObservableObject {
    static let shared = ClipboardManager()
    
    @Published var items: [ClipboardItem] = []
    private let maxItems = 50
    private let userDefaultsKey = "clipboardHistory"
    
    private init() {
        loadHistory()
    }
    
    func addItem(_ text: String) {
        guard !text.isEmpty else { return }
        guard UserDefaults.standard.bool(forKey: "keepHistory") else { return }
        
        let newItem = ClipboardItem(text: text, timestamp: Date())
        
        if items.contains(where: { $0.text == text }) {
            items.removeAll { $0.text == text }
        }
        
        items.insert(newItem, at: 0)
        
        if items.count > maxItems {
            items = Array(items.prefix(maxItems))
        }
        
        saveHistory()
    }
    
    func removeItem(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveHistory()
    }
    
    func clearAll() {
        items.removeAll()
        saveHistory()
    }
    
    func copyItem(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.text, forType: .string)
    }
    
    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else { return }
        
        do {
            items = try JSONDecoder().decode([ClipboardItem].self, from: data)
        } catch {
            DebugLogger.log("Failed to load clipboard history: \(error)")
            items = []
        }
    }
    
    private func saveHistory() {
        do {
            let data = try JSONEncoder().encode(items)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            DebugLogger.log("Failed to save clipboard history: \(error)")
        }
    }
}