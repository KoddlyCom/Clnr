import Cocoa
import SwiftUI
import UserNotifications
import ApplicationServices

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarItem: NSStatusItem!
    private var popover: NSPopover!
    private var keyboardMonitor: Any?
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var commandCCount = 0
    private var lastCommandCTime = Date()
    private let triggerTimeInterval: TimeInterval = 0.5
    private var accessibilityCheckTimer: Timer?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        createStatusBarItem()
        createPopover()
        requestNotificationPermissions()
        testAccessibilityAndStart()
        
        // Update permission manager
        AccessibilityPermissionManager.shared.checkPermission()
        
        // Periodically check for accessibility permission (in case user grants it later)
        accessibilityCheckTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.checkAndStartMonitoringIfNeeded()
            // Also update permission manager
            AccessibilityPermissionManager.shared.checkPermission()
        }
        
        // Listen for settings changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSettingsChange),
            name: NSNotification.Name("ClnrSettingsChanged"),
            object: nil
        )
        
        DebugLogger.log("🚀 Clnr started - Testing accessibility permission")
    }
    
    @objc private func handleSettingsChange() {
        DebugLogger.log("⚙️ Settings changed - restarting monitoring...")
        // Restart monitoring when settings change
        if UserDefaults.standard.bool(forKey: "enableShortcut") {
            testAccessibilityAndStart()
        } else {
            stopKeyboardMonitoring()
            DebugLogger.log("ℹ️ Keyboard shortcut disabled in settings")
        }
    }
    
    private func checkAndStartMonitoringIfNeeded() {
        // Only check if monitoring is not already active
        guard keyboardMonitor == nil && eventTap == nil else { 
            DebugLogger.log("⏭️ Monitoring already active, skipping check")
            return 
        }
        
        // Check if shortcut is enabled
        guard UserDefaults.standard.bool(forKey: "enableShortcut") else { 
            DebugLogger.log("⏭️ Shortcut disabled, skipping check")
            return 
        }
        
        DebugLogger.log("🔄 Periodic check: Testing accessibility permission...")
        
        // Test CGEvent first
        let eventMask = (1 << CGEventType.keyDown.rawValue)
        let testTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                return Unmanaged.passUnretained(event)
            },
            userInfo: nil
        )
        
        if testTap != nil {
            DebugLogger.log("✅ Accessibility permission granted - starting keyboard monitoring")
            CFMachPortInvalidate(testTap!)
            startKeyboardMonitoringWithCGEvent()
            accessibilityCheckTimer?.invalidate()
            accessibilityCheckTimer = nil
        } else {
            // Try NSEvent as fallback
            let testMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown]) { _ in }
            if testMonitor != nil {
                DebugLogger.log("✅ NSEvent works - starting keyboard monitoring")
                NSEvent.removeMonitor(testMonitor!)
                startKeyboardMonitoringWithNSEvent()
                accessibilityCheckTimer?.invalidate()
                accessibilityCheckTimer = nil
            } else {
                DebugLogger.log("⏳ Still waiting for accessibility permission...")
            }
        }
    }
    
    private func testAccessibilityAndStart() {
        DebugLogger.log("🔍 Testing accessibility permission...")
        
        // Check if shortcut is enabled
        guard UserDefaults.standard.bool(forKey: "enableShortcut") else {
            DebugLogger.log("ℹ️ Keyboard shortcut is disabled in settings")
            return
        }
        
        // Check accessibility permission programmatically
        let trusted = AXIsProcessTrusted()
        DebugLogger.log("📋 AXIsProcessTrusted: \(trusted)")
        
        if !trusted {
            DebugLogger.log("⚠️ Accessibility permission not granted according to AXIsProcessTrusted")
            DebugLogger.log("💡 This might happen if:")
            DebugLogger.log("   1. App was rebuilt and macOS sees it as a different app")
            DebugLogger.log("   2. Code signing changed between builds")
            DebugLogger.log("   3. Bundle identifier or path changed")
            
            // Request accessibility permission (this will show system dialog if needed)
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            let accessEnabled = AXIsProcessTrustedWithOptions(options)
            DebugLogger.log("📋 Requested permission, result: \(accessEnabled)")
        }
        
        // Check accessibility permission using CGEvent
        let eventMask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
        let testTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                return Unmanaged.passUnretained(event)
            },
            userInfo: nil
        )
        
        if testTap != nil {
            DebugLogger.log("✅ Accessibility permission granted - CGEvent tap works")
            CFMachPortInvalidate(testTap!)
            startKeyboardMonitoringWithCGEvent()
            // Update permission manager
            AccessibilityPermissionManager.shared.checkPermission()
        } else {
            DebugLogger.log("❌ CGEvent tap creation failed")
            DebugLogger.log("🔍 Debug info:")
            DebugLogger.log("   - Bundle ID: \(Bundle.main.bundleIdentifier ?? "unknown")")
            DebugLogger.log("   - App Path: \(Bundle.main.bundlePath)")
            DebugLogger.log("   - AXIsProcessTrusted: \(trusted)")
            
            // Also try NSEvent as fallback
            let testMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown]) { event in
                DebugLogger.log("🔴 TEST NSEvent: Key detected - \(event.keyCode)")
            }
            
            if testMonitor != nil {
                DebugLogger.log("✅ NSEvent global monitor works - using NSEvent instead")
                NSEvent.removeMonitor(testMonitor!)
                startKeyboardMonitoringWithNSEvent()
                // Update permission manager
                AccessibilityPermissionManager.shared.checkPermission()
            } else {
                DebugLogger.log("❌ Both CGEvent and NSEvent failed")
                DebugLogger.log("👆 Please check System Settings → Privacy & Security → Accessibility → Clnr")
                DebugLogger.log("💡 If Clnr is not in the list, add it manually")
                // Update permission manager with error
                AccessibilityPermissionManager.shared.checkPermission()
                showAccessibilityPermissionAlert()
            }
        }
    }
    
    private func showAccessibilityPermissionAlert() {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "Accessibility Permission Required"
            alert.informativeText = "Clnr needs Accessibility permission to monitor keyboard shortcuts.\n\nPlease enable it in:\nSystem Settings → Privacy & Security → Accessibility → Clnr\n\nThen restart the app."
            alert.alertStyle = .informational
            alert.addButton(withTitle: "Open System Settings")
            alert.addButton(withTitle: "OK")
            
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                // Open System Settings to Accessibility
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                    NSWorkspace.shared.open(url)
                }
            }
        }
    }
    
    private func startKeyboardMonitoringWithCGEvent() {
        // Stop any existing monitor first
        stopKeyboardMonitoring()
        
        DebugLogger.log("🎹 Starting CGEvent tap for keyboard monitoring...")
        
        let eventMask = (1 << CGEventType.keyDown.rawValue)
        
        // Store self reference for callback
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        
        // Use callback with userInfo to access self
        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                // Get AppDelegate from refcon
                guard let refcon = refcon else {
                    return Unmanaged.passUnretained(event)
                }
                
                let appDelegate = Unmanaged<AppDelegate>.fromOpaque(refcon).takeUnretainedValue()
                
                // Get event info
                let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
                let flags = event.flags
                
                // Log every event for debugging
                DebugLogger.log("🔵 CGEvent received - keyCode: \(keyCode), flags: \(flags.rawValue)")
                
                // Check if shortcut is enabled
                guard UserDefaults.standard.bool(forKey: "enableShortcut") else {
                    return Unmanaged.passUnretained(event)
                }
                
                // Check if Command key is pressed
                guard flags.contains(.maskCommand) else {
                    if appDelegate.commandCCount > 0 {
                        appDelegate.commandCCount = 0
                    }
                    return Unmanaged.passUnretained(event)
                }
                
                // Check if C key is pressed (keyCode 8 is 'c')
                guard keyCode == 8 else {
                    if appDelegate.commandCCount > 0 {
                        appDelegate.commandCCount = 0
                    }
                    return Unmanaged.passUnretained(event)
                }
                
                DebugLogger.log("✅ ⌘+C detected via CGEvent (keyCode: \(keyCode))")
                appDelegate.handleCommandC()
                
                // Pass the event through so normal copy still works
                return Unmanaged.passUnretained(event)
            },
            userInfo: selfPtr
        )
        
        if let tap = eventTap {
            runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
            if let source = runLoopSource {
                // Add to main run loop
                CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
                CGEvent.tapEnable(tap: tap, enable: true)
                DebugLogger.log("✅ CGEvent tap monitoring started successfully on main run loop")
            } else {
                DebugLogger.log("❌ Failed to create run loop source")
            }
        } else {
            DebugLogger.log("❌ Failed to create CGEvent tap - accessibility permission may be missing")
            // Fallback to NSEvent
            startKeyboardMonitoringWithNSEvent()
        }
    }
    
    
    private func startKeyboardMonitoringWithNSEvent() {
        // Stop any existing monitor first
        stopKeyboardMonitoring()
        
        DebugLogger.log("🎹 Starting NSEvent global monitor for keyboard monitoring...")
        
        // Monitor ALL key events first to see if we're getting anything
        // Note: addGlobalMonitorForEvents only works when app is NOT in foreground
        keyboardMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown]) { [weak self] event in
            guard let self = self else { return }
            
            // Log EVERY event to see what we're getting
            let keyCode = event.keyCode
            let modifiers = event.modifierFlags
            let chars = event.characters ?? "nil"
            let charsIgnoringMods = event.charactersIgnoringModifiers ?? "nil"
            
            DebugLogger.log("🔵 NSEvent [keyDown] - keyCode: \(keyCode), modifiers: \(modifiers.rawValue), chars: '\(chars)', charsIgnoringMods: '\(charsIgnoringMods)'")
            
            // Check if shortcut is enabled in settings
            guard UserDefaults.standard.bool(forKey: "enableShortcut") else { 
                DebugLogger.log("  ⏸️ Shortcut disabled in settings")
                return 
            }
            
            // Only process Command+C when Command is held
            guard modifiers.contains(.command) else { 
                DebugLogger.log("  ⏸️ Command key not held (modifiers: \(modifiers))")
                // Reset counter if Command is not held
                if self.commandCCount > 0 {
                    self.commandCCount = 0
                }
                return 
            }
            
            // Try both characters and charactersIgnoringModifiers
            let lowerChars = charsIgnoringMods.lowercased()
            guard lowerChars == "c" || chars.lowercased() == "c" else { 
                DebugLogger.log("  ⏸️ Not 'c' key (chars: '\(chars)', charsIgnoringMods: '\(charsIgnoringMods)')")
                // Reset counter if it's not C key
                if self.commandCCount > 0 {
                    self.commandCCount = 0
                }
                return 
            }
            
            DebugLogger.log("✅ ⌘+C detected while Command held (keyCode: \(keyCode))")
            self.handleCommandC()
        }
        
        if keyboardMonitor != nil {
            DebugLogger.log("✅ NSEvent ⌘+C+C shortcut monitoring started")
            DebugLogger.log("📝 Now try pressing ⌘+C - you should see events in console")
        } else {
            DebugLogger.log("❌ Failed to start NSEvent keyboard monitoring")
        }
    }
    
    private func handleCommandC() {
        let currentTime = Date()
        let timeDifference = currentTime.timeIntervalSince(lastCommandCTime)
        
        DebugLogger.log("Time since last C: \(String(format: "%.3f", timeDifference))s")
        
        // If more than 0.8 seconds passed, reset counter (slightly shorter window for better UX)
        if timeDifference > 0.8 {
            commandCCount = 1
            DebugLogger.log("First C press (counter reset)")
        } else {
            commandCCount += 1
            DebugLogger.log("Rapid C press #\(commandCCount)")
        }
        
        lastCommandCTime = currentTime
        
        // Trigger cleaning on second C press
        if commandCCount >= 2 {
            commandCCount = 0
            DebugLogger.log("🚀 DOUBLE C DETECTED WHILE COMMAND HELD - CLEANING!")
            
            // Use a small delay to ensure clipboard has been updated by the system copy action
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                self.cleanClipboard()
            }
        }
    }
    
    private func cleanClipboard() {
        let pasteboard = NSPasteboard.general
        
        guard let clipboardText = pasteboard.string(forType: .string) else { 
            DebugLogger.log("No text in clipboard")
            return 
        }
        
        DebugLogger.log("Cleaning \(clipboardText.count) chars...")
        
        let cleanedText = TextCleaner.shared.cleanText(clipboardText, forceCompleteClean: true)
        
        pasteboard.clearContents()
        pasteboard.setString(cleanedText, forType: .string)
        
        ClipboardManager.shared.addItem(cleanedText)
        showNotification()
        
        DebugLogger.log("✅ Clipboard cleaned!")
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        stopKeyboardMonitoring()
        accessibilityCheckTimer?.invalidate()
        accessibilityCheckTimer = nil
        NotificationCenter.default.removeObserver(self)
    }
    
    private func createStatusBarItem() {
        statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let statusButton = statusBarItem.button {
            // Use our dedicated status bar icon
            if let statusIcon = NSImage(named: "StatusBarIcon") {
                statusIcon.size = NSSize(width: 18, height: 18)
                statusButton.image = statusIcon
            } else {
                // Fallback to system symbol if status bar icon not found
                statusButton.image = NSImage(systemSymbolName: "text.alignleft", accessibilityDescription: "Clnr")
            }
            statusButton.target = self
            statusButton.action = #selector(togglePopover)
            
            // Create right-click menu
            let menu = NSMenu()
            
            let openItem = NSMenuItem(title: "Open Clnr", action: #selector(togglePopover), keyEquivalent: "")
            openItem.target = self
            menu.addItem(openItem)
            
            let cleanItem = NSMenuItem(title: "Clean Clipboard Now", action: #selector(cleanClipboardMenu), keyEquivalent: "")
            cleanItem.target = self
            menu.addItem(cleanItem)
            
            menu.addItem(NSMenuItem.separator())
            
            let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
            quitItem.target = self
            menu.addItem(quitItem)
            
            // Set the menu for right-click
            statusButton.menu = menu
        }
    }
    
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(self)
    }
    
    @objc private func cleanClipboardMenu() {
        DebugLogger.log("🖱️ Manual clean from menu")
        cleanClipboard()
    }
    
    
    private func createPopover() {
        popover = NSPopover()
        popover.contentSize = NSSize(width: 450, height: 520)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: ContentView())
    }
    
    @objc private func togglePopover() {
        if let button = statusBarItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
            }
        }
    }
    
    private func stopKeyboardMonitoring() {
        // Stop CGEvent tap
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            if let source = runLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
            }
            CFMachPortInvalidate(tap)
            eventTap = nil
            runLoopSource = nil
            DebugLogger.log("🛑 CGEvent tap stopped")
        }
        
        // Stop NSEvent monitor
        if let monitor = keyboardMonitor {
            NSEvent.removeMonitor(monitor)
            keyboardMonitor = nil
            DebugLogger.log("🛑 NSEvent monitoring stopped")
        }
    }
    
    private func requestNotificationPermissions() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                DebugLogger.log("Notification permission error: \(error)")
            }
        }
    }
    
    private func showNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Clipboard Cleaned"
        content.body = "Text has been cleaned and is ready to paste"
        content.sound = nil
        
        // Add app icon to notification
        if let appIcon = getAppIcon() {
            content.attachments = [appIcon]
        }
        
        let request = UNNotificationRequest(identifier: "clipboard-cleaned", content: content, trigger: nil)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                DebugLogger.log("Notification error: \(error)")
            }
        }
    }
    
    private func getAppIcon() -> UNNotificationAttachment? {
        // Try to get icon from Assets.xcassets
        guard let iconImage = NSImage(named: "AppIcon") ?? NSApplication.shared.applicationIconImage else {
            DebugLogger.log("⚠️ Could not find app icon")
            return nil
        }
        
        // Resize icon to appropriate size for notification (64x64 or 128x128)
        let targetSize: CGFloat = 128
        let iconSize = NSSize(width: targetSize, height: targetSize)
        let resizedIcon = NSImage(size: iconSize)
        
        resizedIcon.lockFocus()
        NSGraphicsContext.current?.imageInterpolation = .high
        iconImage.draw(in: NSRect(origin: .zero, size: iconSize),
                      from: NSRect(origin: .zero, size: iconImage.size),
                      operation: .sourceOver,
                      fraction: 1.0)
        resizedIcon.unlockFocus()
        
        // Convert to PNG data
        guard let tiffData = resizedIcon.tiffRepresentation,
              let bitmapRep = NSBitmapImageRep(data: tiffData),
              let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
            DebugLogger.log("⚠️ Could not convert icon to PNG")
            return nil
        }
        
        // Save to temporary file
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("clnr-notification-icon-\(UUID().uuidString).png")
        
        do {
            try pngData.write(to: tempURL)
            
            // Create notification attachment
            let attachment = try UNNotificationAttachment(
                identifier: "app-icon",
                url: tempURL,
                options: [
                    UNNotificationAttachmentOptionsTypeHintKey: "png",
                    UNNotificationAttachmentOptionsThumbnailHiddenKey: false
                ]
            )
            
            return attachment
        } catch {
            DebugLogger.log("⚠️ Failed to create notification icon attachment: \(error)")
            return nil
        }
    }
}