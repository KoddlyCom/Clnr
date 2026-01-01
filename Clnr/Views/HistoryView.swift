import SwiftUI

struct HistoryView: View {
    @Binding var currentView: ContentView.ViewType
    @ObservedObject private var clipboardManager = ClipboardManager.shared
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            if clipboardManager.items.isEmpty {
                emptyStateView
            } else {
                historyList
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: { currentView = .main }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                Spacer()
                
                Text("History")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button("Clear All") {
                    clipboardManager.clearAll()
                }
                .buttonStyle(.bordered)
                .disabled(clipboardManager.items.isEmpty)
            }
            
            if !clipboardManager.items.isEmpty {
                HStack {
                    Text("\(clipboardManager.items.count) items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("Items from both manual cleaning and ⌘+C+C shortcut")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "clock")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No History Yet")
                .font(.title3)
                .fontWeight(.medium)
            
            VStack(spacing: 8) {
                Text("History saves both manual cleaning and ⌘+C+C shortcut cleaning.")
                Text("Use 'Copy' button or ⌘+C+C shortcut - both are saved here.")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
            
            Spacer()
        }
    }
    
    private var historyList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(clipboardManager.items) { item in
                    HistoryRowView(item: item, clipboardManager: clipboardManager)
                }
            }
            .padding()
        }
    }
}

struct HistoryRowView: View {
    let item: ClipboardItem
    let clipboardManager: ClipboardManager
    @State private var isHovered = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text(item.preview)
                    .font(.system(.body, design: .monospaced))
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                HStack {
                    Text(item.relativeTime)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(item.text.count) chars")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            VStack(spacing: 8) {
                Button(action: {
                    clipboardManager.copyItem(item)
                }) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 16))
                }
                .buttonStyle(.bordered)
                .help("Copy to clipboard")
                
                Button(action: {
                    clipboardManager.removeItem(item)
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 16))
                        .foregroundColor(.red)
                }
                .buttonStyle(.bordered)
                .help("Delete item")
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.secondary.opacity(isHovered ? 0.3 : 0.1), lineWidth: 1)
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.1)) {
                isHovered = hovering
            }
        }
    }
}