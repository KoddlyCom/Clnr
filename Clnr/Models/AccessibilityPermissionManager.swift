import Foundation
import ApplicationServices

class AccessibilityPermissionManager: ObservableObject {
    static let shared = AccessibilityPermissionManager()
    
    @Published var hasPermission: Bool = false
    @Published var isChecking: Bool = false
    @Published var errorMessage: String? = nil
    
    private let firstLaunchKey = "hasShownFirstLaunchPermissionInfo"
    
    var shouldShowMessage: Bool {
        let hasShownFirstLaunch = UserDefaults.standard.bool(forKey: firstLaunchKey)
        
        // First launch: always show (permission or not)
        if !hasShownFirstLaunch {
            return true
        }
        
        // Subsequent launches: only show if no permission
        return !hasPermission
    }
    
    private init() {
        checkPermission()
    }
    
    func checkPermission() {
        isChecking = true
        
        // Check if shortcut is enabled
        guard UserDefaults.standard.bool(forKey: "enableShortcut") else {
            hasPermission = false
            errorMessage = nil
            isChecking = false
            return
        }
        
        // Check if this is first launch BEFORE checking permission
        let hasShownFirstLaunch = UserDefaults.standard.bool(forKey: firstLaunchKey)
        let isFirstLaunch = !hasShownFirstLaunch
        
        // Check accessibility permission programmatically
        let trusted = AXIsProcessTrusted()
        
        // Also test if we can actually create a CGEvent tap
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
            CFMachPortInvalidate(testTap!)
            hasPermission = true
            
            // On first launch, ALWAYS show info message (even if permission is granted)
            // Don't clear errorMessage if it's first launch
            if isFirstLaunch {
                errorMessage = "Accessibility permission is enabled. You can use ⌘+C+C shortcut to clean clipboard instantly. Make sure to restart the app if you just granted permission."
            } else {
                // Only clear message on subsequent launches if permission is granted
                errorMessage = nil
            }
        } else {
            hasPermission = false
            if !trusted {
                errorMessage = "Accessibility permission is required for keyboard shortcuts to work. Please enable it in System Settings → Privacy & Security → Accessibility → Clnr, then restart the app."
            } else {
                errorMessage = "Accessibility permission may not be working correctly. Please check System Settings → Privacy & Security → Accessibility → Clnr, then restart the app."
            }
        }
        
        // Don't mark first launch as shown here - let the user dismiss the message first
        // Flag will be set when user dismisses the message or restarts the app
        
        isChecking = false
    }
    
    func markFirstLaunchAsShown() {
        UserDefaults.standard.set(true, forKey: firstLaunchKey)
    }
    
    func requestPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        // Check again after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.checkPermission()
        }
    }
}

