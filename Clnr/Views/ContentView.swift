import SwiftUI

struct ContentView: View {
    @State private var rawText = ""
    @State private var cleanedText = ""
    @State private var currentView: ViewType = .main
    @State private var keepBasicHTML = false
    @ObservedObject private var textCleaner = TextCleaner.shared
    @ObservedObject private var clipboardManager = ClipboardManager.shared
    @ObservedObject private var permissionManager = AccessibilityPermissionManager.shared
    
    enum ViewType {
        case main
        case settings
        case history
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            switch currentView {
            case .main:
                mainView
            case .settings:
                SettingsView(currentView: $currentView)
            case .history:
                HistoryView(currentView: $currentView)
            }
        }
        .frame(width: 450, height: 520)
        .background(Color(NSColor.windowBackgroundColor))
        .onAppear {
            loadSettings()
        }
    }
    
    private var headerView: some View {
        HStack {
            Text("Clnr")
                .font(.title2)
                .fontWeight(.bold)
            
            Spacer()
            
            HStack(spacing: 12) {
                Button(action: { currentView = .history }) {
                    Image(systemName: "clock")
                        .font(.system(size: 16))
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(currentView == .history)
                
                Button(action: { currentView = .settings }) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 16))
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(currentView == .settings)
                
                Button(action: { NSApplication.shared.terminate(nil) }) {
                    Image(systemName: "xmark.circle")
                        .font(.system(size: 16))
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                .help("Quit App")
            }
        }
        .padding()
    }
    
    private var mainView: some View {
        VStack(spacing: 16) {
            // Show permission message if needed (first launch always, subsequent only if no permission)
            if permissionManager.shouldShowMessage {
                if let errorMessage = permissionManager.errorMessage {
                    permissionErrorView(message: errorMessage, isSuccess: permissionManager.hasPermission)
                } else if !UserDefaults.standard.bool(forKey: "hasShownFirstLaunchPermissionInfo") && permissionManager.hasPermission {
                    // First launch with permission but no message set - use fallback
                    permissionErrorView(
                        message: "Accessibility permission is enabled. You can use ⌘+C+C shortcut to clean clipboard instantly. Make sure to restart the app if you just granted permission.",
                        isSuccess: true
                    )
                }
            }
            
            infoBar
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Raw Text")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(rawText.count) chars")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                AttributedTextEditor(text: $rawText)
                    .frame(height: 120)
                    .background(Color(NSColor.textBackgroundColor))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                    )
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Cleaned Text")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(cleanedText.count) chars")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                TextEditor(text: .constant(cleanedText))
                    .font(.system(.body, design: .monospaced))
                    .frame(height: 120)
                    .disabled(true)
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                    )
            }
            
            VStack(spacing: 12) {
                Toggle("Keep basic HTML tags (h2, ul, ol, li, strong, a)", isOn: $keepBasicHTML)
                    .font(.caption)
                    .onChange(of: keepBasicHTML) { newValue in
                        UserDefaults.standard.set(newValue, forKey: "keepBasicHTML")
                        if !rawText.isEmpty {
                            cleanText()
                        }
                    }
                
                HStack(spacing: 12) {
                    Button("Get & Clean") {
                        getFromClipboard()
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Copy") {
                        copyToClipboard()
                    }
                    .buttonStyle(.bordered)
                    .disabled(cleanedText.isEmpty)
                }
            }
            
            Spacer()
        }
        .padding()
        .onChange(of: rawText) { _ in
            cleanText()
        }
    }
    
    private func permissionErrorView(message: String, isSuccess: Bool) -> some View {
        let hasShownFirstLaunch = UserDefaults.standard.bool(forKey: "hasShownFirstLaunchPermissionInfo")
        let isFirstLaunch = !hasShownFirstLaunch
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: isSuccess && !isFirstLaunch ? "checkmark.circle.fill" : "info.circle.fill")
                    .foregroundColor(isSuccess && !isFirstLaunch ? .green : .blue)
                
                Text(isFirstLaunch && isSuccess ? "Welcome to Clnr" : (isSuccess ? "Permission Enabled" : "Accessibility Permission Required"))
                    .font(.headline)
                    .foregroundColor(isFirstLaunch && isSuccess ? .blue : (isSuccess ? .green : .orange))
                
                Spacer()
                
                // Dismiss button for all messages
                Button(action: {
                    let hasShownFirstLaunch = UserDefaults.standard.bool(forKey: "hasShownFirstLaunchPermissionInfo")
                    if !hasShownFirstLaunch {
                        // Mark first launch as shown when user dismisses
                        AccessibilityPermissionManager.shared.markFirstLaunchAsShown()
                    }
                    AccessibilityPermissionManager.shared.errorMessage = nil
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            
            if !isSuccess {
                HStack(spacing: 12) {
                    Button("Open System Settings") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Check Again") {
                        AccessibilityPermissionManager.shared.checkPermission()
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Restart App") {
                        // Restart the app
                        let task = Process()
                        task.launchPath = "/usr/bin/open"
                        task.arguments = ["-n", "-a", Bundle.main.bundlePath]
                        task.launch()
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            NSApplication.shared.terminate(nil)
                        }
                    }
                    .buttonStyle(.bordered)
                }
            } else if isFirstLaunch {
                // Show restart button on first launch even if permission is granted
                Button("Restart App") {
                    // Restart the app
                    let task = Process()
                    task.launchPath = "/usr/bin/open"
                    task.arguments = ["-n", "-a", Bundle.main.bundlePath]
                    task.launch()
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        NSApplication.shared.terminate(nil)
                    }
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(isFirstLaunch && isSuccess ? Color.blue.opacity(0.1) : (isSuccess ? Color.green.opacity(0.1) : Color.orange.opacity(0.1)))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isFirstLaunch && isSuccess ? Color.blue.opacity(0.3) : (isSuccess ? Color.green.opacity(0.3) : Color.orange.opacity(0.3)), lineWidth: 1)
        )
    }
    
    private var infoBar: some View {
        HStack {
            Image(systemName: "info.circle")
                .foregroundColor(.blue)
            
            Text("Hold ⌘ and press C twice (⌘+(C+C)) to clean clipboard instantly. Restart the app if doesnt work.")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(8)
    }
    
    private func loadSettings() {
        keepBasicHTML = UserDefaults.standard.bool(forKey: "keepBasicHTML")
        
        let defaults: [String: Any] = [
            "enableShortcut": true,
            "numberOfCopyActions": 2,
            "showNotification": true,
            "keepHistory": true,
            "removeLeadingWhitespace": true,
            "fixLineBreaks": true,
            "normalizeNewlines": true,
            "removeTrailingNewlines": true
        ]
        
        for (key, value) in defaults {
            if UserDefaults.standard.object(forKey: key) == nil {
                UserDefaults.standard.set(value, forKey: key)
            }
        }
    }
    
    private func getFromClipboard() {
        let pasteboard = NSPasteboard.general
        
        // Try to get HTML first (preserves formatting)
        if let htmlData = pasteboard.string(forType: .html) {
            rawText = htmlData
        } else if let clipboardText = pasteboard.string(forType: .string) {
            rawText = clipboardText
        }
    }
    
    private func cleanText() {
        cleanedText = textCleaner.cleanText(rawText)
    }
    
    private func copyToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(cleanedText, forType: .string)
        
        if UserDefaults.standard.bool(forKey: "keepHistory") {
            clipboardManager.addItem(cleanedText)
        }
    }
}
