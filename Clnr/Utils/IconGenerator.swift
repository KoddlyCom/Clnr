import Cocoa
import CoreGraphics

class IconGenerator {
    static func generateAppIcons() {
        let sizes: [CGFloat] = [16, 32, 64, 128, 256, 512, 1024]
        
        for size in sizes {
            let icon = createIcon(size: size)
            saveIcon(icon, size: size)
        }
        
        // Generate special status bar icon
        let statusBarIcon = createStatusBarIcon()
        saveStatusBarIcon(statusBarIcon)
        
        print("✅ App icons generated successfully!")
    }
    
    private static func createIcon(size: CGFloat) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size))
        
        image.lockFocus()
        
        // Background - Clean blue gradient
        let context = NSGraphicsContext.current?.cgContext
        context?.saveGState()
        
        // Create gradient background
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let colors = [
            CGColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0),  // Light blue
            CGColor(red: 0.1, green: 0.3, blue: 0.7, alpha: 1.0)   // Darker blue
        ]
        
        guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: [0.0, 1.0]) else {
            image.unlockFocus()
            return image
        }
        
        // Add rounded corners first (before drawing gradient)
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        let cornerRadius = size * 0.18  // Moderate border radius - not too sharp, not too rounded
        let roundedRect = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)
        roundedRect.setClip()
        
        // Draw gradient background
        context?.drawLinearGradient(gradient, 
                                   start: CGPoint(x: 0, y: size), 
                                   end: CGPoint(x: 0, y: 0), 
                                   options: [])
        
        // Draw cleaning symbol - stylized "C" with sparkles
        context?.setFillColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0))
        
        // Main "C" shape
        let centerX = size / 2
        let centerY = size / 2
        let radius = size * 0.25
        let thickness = size * 0.08
        
        // Create "C" path
        let cPath = NSBezierPath()
        cPath.appendArc(withCenter: NSPoint(x: centerX, y: centerY),
                       radius: radius,
                       startAngle: 45,
                       endAngle: 315,
                       clockwise: false)
        cPath.lineWidth = thickness
        cPath.lineCapStyle = .round
        NSColor.white.setStroke()
        cPath.stroke()
        
        // Add sparkle effects
        drawSparkle(at: NSPoint(x: centerX + radius * 0.7, y: centerY + radius * 0.5), size: size * 0.06)
        drawSparkle(at: NSPoint(x: centerX + radius * 0.9, y: centerY - radius * 0.3), size: size * 0.04)
        drawSparkle(at: NSPoint(x: centerX - radius * 0.8, y: centerY + radius * 0.8), size: size * 0.05)
        
        context?.restoreGState()
        image.unlockFocus()
        
        return image
    }
    
    private static func drawSparkle(at point: NSPoint, size: CGFloat) {
        NSColor.white.setFill()
        
        // Draw 4-pointed star
        let starPath = NSBezierPath()
        starPath.move(to: NSPoint(x: point.x, y: point.y + size))
        starPath.line(to: NSPoint(x: point.x + size * 0.2, y: point.y + size * 0.2))
        starPath.line(to: NSPoint(x: point.x + size, y: point.y))
        starPath.line(to: NSPoint(x: point.x + size * 0.2, y: point.y - size * 0.2))
        starPath.line(to: NSPoint(x: point.x, y: point.y - size))
        starPath.line(to: NSPoint(x: point.x - size * 0.2, y: point.y - size * 0.2))
        starPath.line(to: NSPoint(x: point.x - size, y: point.y))
        starPath.line(to: NSPoint(x: point.x - size * 0.2, y: point.y + size * 0.2))
        starPath.close()
        starPath.fill()
    }
    
    // Create status bar specific icon (22x22, template style)
    private static func createStatusBarIcon() -> NSImage {
        let size: CGFloat = 22
        let image = NSImage(size: NSSize(width: size, height: size))
        
        image.lockFocus()
        
        let context = NSGraphicsContext.current?.cgContext
        context?.saveGState()
        
        // Black icon for template - macOS will handle dark/light mode
        context?.setFillColor(CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0))
        
        // Simple "C" shape for status bar
        let centerX = size / 2
        let centerY = size / 2
        let radius = size * 0.3
        let thickness = size * 0.15
        
        let cPath = NSBezierPath()
        cPath.appendArc(withCenter: NSPoint(x: centerX, y: centerY),
                       radius: radius,
                       startAngle: 45,
                       endAngle: 315,
                       clockwise: false)
        cPath.lineWidth = thickness
        cPath.lineCapStyle = .round
        NSColor.black.setStroke()
        cPath.stroke()
        
        context?.restoreGState()
        image.unlockFocus()
        
        return image
    }
    
    private static func saveStatusBarIcon(_ icon: NSImage) {
        guard let tiffData = icon.tiffRepresentation,
              let bitmapRep = NSBitmapImageRep(data: tiffData),
              let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
            print("❌ Failed to generate status bar icon")
            return
        }
        
        let filename = "statusbar_icon.png"
        
        // Save to Documents/ClnrIcons
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let iconsFolder = documentsPath.appendingPathComponent("ClnrIcons")
        
        do {
            try FileManager.default.createDirectory(at: iconsFolder, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print("❌ Failed to create ClnrIcons folder: \(error)")
            return
        }
        
        let iconPath = iconsFolder.appendingPathComponent(filename)
        
        do {
            try pngData.write(to: iconPath)
            print("✅ Generated status bar icon: \(iconPath.path)")
        } catch {
            print("❌ Failed to save status bar icon: \(error)")
        }
    }

    private static func saveIcon(_ icon: NSImage, size: CGFloat) {
        guard let tiffData = icon.tiffRepresentation,
              let bitmapRep = NSBitmapImageRep(data: tiffData),
              let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
            print("❌ Failed to generate icon for size \(size)")
            return
        }
        
        let filename = "icon_\(Int(size))x\(Int(size)).png"
        
        // Save to Documents/ClnrIcons for manual integration
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let iconsFolder = documentsPath.appendingPathComponent("ClnrIcons")
        
        // Create ClnrIcons folder if it doesn't exist
        do {
            try FileManager.default.createDirectory(at: iconsFolder, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print("❌ Failed to create ClnrIcons folder: \(error)")
            return
        }
        
        let iconPath = iconsFolder.appendingPathComponent(filename)
        
        do {
            try pngData.write(to: iconPath)
            print("✅ Generated: \(filename) at \(iconPath.path)")
        } catch {
            print("❌ Failed to save \(filename): \(error)")
        }
    }
}