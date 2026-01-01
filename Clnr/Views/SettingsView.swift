import SwiftUI

struct SettingsView: View {
    @Binding var currentView: ContentView.ViewType
    @StateObject private var updateChecker = UpdateChecker.shared
    @State private var enableShortcut: Bool = true
    @State private var numberOfCopyActions: Int = 2
    @State private var showNotification: Bool = true
    @State private var showMainWindowOnStart: Bool = false
    @State private var keepHistory: Bool = true
    @State private var removeLeadingWhitespace: Bool = true
    @State private var fixLineBreaks: Bool = true
    @State private var normalizeNewlines: Bool = true
    @State private var removeTrailingNewlines: Bool = true
    @State private var showUpdateAlert = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerView
                
                shortcutSection
                notificationSection
                windowSection
                historySection
                textCleaningSection
                aboutSection
                
                Spacer(minLength: 20)
            }
            .padding()
        }
        .onAppear {
            loadSettings()
        }
        .alert(updateChecker.updateAvailable ? "Update Available" : (updateChecker.errorMessage != nil ? "Update Check Failed" : "Up to Date"), isPresented: $showUpdateAlert) {
            if updateChecker.updateAvailable {
                Button("Download") {
                    updateChecker.openDownloadPage()
                }
                Button("Later", role: .cancel) {}
            } else {
                Button("OK") {}
            }
        } message: {
            if updateChecker.isChecking {
                Text("Checking for updates...")
            } else if updateChecker.updateAvailable {
                if let version = updateChecker.latestVersion {
                    let notes = updateChecker.releaseNotes?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                    if notes.isEmpty {
                        Text("A new version (\(version)) is available!")
                    } else {
                        Text("A new version (\(version)) is available!\n\n\(notes)")
                    }
                } else {
                    Text("A new version is available!")
                }
            } else if let error = updateChecker.errorMessage {
                Text("Error: \(error)")
            } else {
                Text("You're using the latest version (\(updateChecker.currentVersion)).")
            }
        }
    }
    
    private var headerView: some View {
        HStack {
            Button(action: { currentView = .main }) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            Text("Settings")
                .font(.title2)
                .fontWeight(.bold)
        }
    }
    
    private var shortcutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Keyboard Shortcut")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Enable ⌘+C+C shortcut", isOn: $enableShortcut)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hold ⌘ and press C twice quickly to clean clipboard")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Shortcut works globally in any application")
                        .font(.caption)
                        .foregroundColor(.green)
                        .fontWeight(.medium)
                }
            }
        }
        .onChange(of: enableShortcut) { newValue in
            UserDefaults.standard.set(newValue, forKey: "enableShortcut")
            // Notify AppDelegate to restart monitoring
            NotificationCenter.default.post(name: NSNotification.Name("ClnrSettingsChanged"), object: nil)
        }
    }
    
    private var notificationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notifications")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Show notification", isOn: $showNotification)
                
                Text("Show a notification each time clipboard cleaning is activated")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .onChange(of: showNotification) { newValue in
            UserDefaults.standard.set(newValue, forKey: "showNotification")
        }
    }
    
    private var windowSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Window")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Show main window on start", isOn: $showMainWindowOnStart)
                
                Text("Show the main window when the application starts up")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .onChange(of: showMainWindowOnStart) { newValue in
            UserDefaults.standard.set(newValue, forKey: "showMainWindowOnStart")
        }
    }
    
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("History")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Keep clipboard history", isOn: $keepHistory)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Save cleaned items to history from both manual cleaning and ⌘C+C shortcut")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("⌘C+C shortcut save to history")
                        .font(.caption)
                        .foregroundColor(.green)
                        .fontWeight(.medium)
                }
            }
        }
        .onChange(of: keepHistory) { newValue in
            UserDefaults.standard.set(newValue, forKey: "keepHistory")
        }
    }
    
    private var textCleaningSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Text Cleaning Options")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("Remove leading whitespace", isOn: $removeLeadingWhitespace)
                    Text("Remove spaces/tabs at beginning of each line")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("Fix line breaks", isOn: $fixLineBreaks)
                    Text("Join lines broken mid-sentence")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("Normalize newlines", isOn: $normalizeNewlines)
                    Text("Convert 3+ consecutive newlines to maximum 2")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("Remove trailing newlines", isOn: $removeTrailingNewlines)
                    Text("Remove whitespace/newlines after last character")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .onChange(of: removeLeadingWhitespace) { newValue in
            UserDefaults.standard.set(newValue, forKey: "removeLeadingWhitespace")
        }
        .onChange(of: fixLineBreaks) { newValue in
            UserDefaults.standard.set(newValue, forKey: "fixLineBreaks")
        }
        .onChange(of: normalizeNewlines) { newValue in
            UserDefaults.standard.set(newValue, forKey: "normalizeNewlines")
        }
        .onChange(of: removeTrailingNewlines) { newValue in
            UserDefaults.standard.set(newValue, forKey: "removeTrailingNewlines")
        }
    }
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    if let appIcon = NSImage(named: "AppIcon") {
                        Image(nsImage: appIcon)
                            .resizable()
                            .frame(width: 32, height: 32)
                            .cornerRadius(6)
                    } else {
                        Image(systemName: "text.alignleft")
                            .font(.title)
                            .foregroundColor(.accentColor)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Clnr")
                            .font(.title3)
                            .fontWeight(.bold)
                        Text("Version \(updateChecker.currentVersion)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack(spacing: 4) {
                    Text("Created for")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Link("Koddly", destination: URL(string: "https://koddly.com")!)
                        .font(.caption)
                        .foregroundColor(.blue)
                    
                    Text("• Copyright © 2026")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Koddly")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(". All rights reserved.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 8) {
                    Link(destination: URL(string: "https://clnr.koddly.com")!) {
                        HStack(spacing: 6) {
                            Image(systemName: "globe")
                                .font(.caption)
                            Text("Website")
                                .font(.caption)
                        }
                    }
                    .buttonStyle(.bordered)
                    
                    Link(destination: URL(string: "https://github.com/KoddlyCom/clnr")!) {
                        HStack(spacing: 6) {
                            Image(systemName: "link")
                                .font(.caption)
                            Text("GitHub")
                                .font(.caption)
                        }
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Check for Updates") {
                        Task {
                            await updateChecker.checkForUpdates()
                            if updateChecker.updateAvailable {
                                showUpdateAlert = true
                            } else if updateChecker.errorMessage == nil && !updateChecker.isChecking {
                                // Show "up to date" message
                                showUpdateAlert = true
                            }
                        }
                    }
                    .buttonStyle(.bordered)
                    .disabled(updateChecker.isChecking)
                }
                
                HStack(spacing: 4) {
                    Text("Created by")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Link("Evrim267", destination: URL(string: "https://evrim267.dev/")!)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                .padding(.top, 4)
            }
        }
    }
    
    private func loadSettings() {
        enableShortcut = UserDefaults.standard.bool(forKey: "enableShortcut")
        numberOfCopyActions = UserDefaults.standard.integer(forKey: "numberOfCopyActions")
        showNotification = UserDefaults.standard.bool(forKey: "showNotification")
        showMainWindowOnStart = UserDefaults.standard.bool(forKey: "showMainWindowOnStart")
        keepHistory = UserDefaults.standard.bool(forKey: "keepHistory")
        removeLeadingWhitespace = UserDefaults.standard.bool(forKey: "removeLeadingWhitespace")
        fixLineBreaks = UserDefaults.standard.bool(forKey: "fixLineBreaks")
        normalizeNewlines = UserDefaults.standard.bool(forKey: "normalizeNewlines")
        removeTrailingNewlines = UserDefaults.standard.bool(forKey: "removeTrailingNewlines")
        
        if numberOfCopyActions == 0 {
            numberOfCopyActions = 2
        }
    }
}