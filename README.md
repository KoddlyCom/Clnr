<img src="https://clnr.koddly.com/assets/icon.png" alt="Clnr Icon" width="450">

# Clnr

> Clean HTML, tracking parameters, and formatting from your clipboard

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)](https://swift.org)
[![macOS](https://img.shields.io/badge/macOS-13.0+-blue.svg)](https://www.apple.com/macos)

**Download** the latest version from [Releases](https://github.com/KoddlyCom/Clnr/releases/latest)

## Features

- 🚀 **Quick cleaning** with ⌘C+C keyboard shortcut
- 🔒 **Privacy first** - no automatic monitoring
- 🧹 **Removes** HTML, CSS, JavaScript, UTM parameters
- 📋 **Optional history** for manual copies
- ⚙️ **Customizable** text cleaning options
- 💻 **Native macOS** menu bar app
- 🌐 **100% local** - no internet required

## Screenshots

<img src="https://clnr.koddly.com/assets/screenshot.png" alt="Clnr Interface" width="450">

*Clnr's clean and intuitive interface showing before and after text cleaning*

## How It Works

**Privacy & Control First:**
- Single ⌘C works exactly as normal macOS copy
- Press ⌘C twice quickly (⌘C+C) to clean the text you just copied
- No automatic monitoring of every clipboard action
- Only saves to history when you explicitly copy from the app interface

## Installation

### Download

Download the latest version from [Releases](https://github.com/KoddlyCom/Clnr/releases/latest)

1. Download the `.dmg` file
2. Open it and drag Clnr to Applications
3. Launch from Applications or Spotlight

### Build from Source

```bash
git clone https://github.com/KoddlyCom/Clnr.git
cd clnr
open Clnr.xcodeproj
# Build in Xcode (⌘+B)
```

## Usage

### Quick Cleaning (Recommended)
1. Copy text with ⌘C+C (works normally)
2. Your clipboard is now cleaned!
3. Paste anywhere with ⌘V

### Manual Cleaning
1. Click the menu bar icon
2. Click "Get & Clean" to fetch from clipboard
3. Review the cleaned text
4. Click "Copy" to save to clipboard and history

## What Gets Cleaned

### HTML & Formatting
- All HTML tags (or keep basic ones like h2, strong, a)
- CSS styles and inline styling
- JavaScript code blocks
- HTML entities (&nbsp;, &amp;, etc.)

### Tracking Parameters
- UTM parameters (utm_source, utm_medium, etc.)
- Social media tracking (fbclid, gclid, msclkid)
- Analytics parameters (_ga, mc_cid, etc.)

### Text Formatting
- Leading whitespace removal
- Fix broken line breaks
- Normalize multiple newlines
- Remove trailing whitespace

## Settings

Access settings by clicking the gear icon in the app:

- **Show notifications**: Get feedback when cleaning happens
- **Keep history**: Save manually copied items (shortcut cleaning never saves)
- **Text cleaning options**: Customize what gets cleaned

## Requirements

- macOS 13.0 (Ventura) or later
- Accessibility permission (for keyboard monitoring)

## Privacy

- **No internet connection** required or used
- **No data collection** or analytics
- **All processing local** on your device
- **No automatic monitoring** - only cleans when you trigger it
- **Full control** over what gets saved to history

## Development

### Project Structure
```
Clnr/
├── Clnr/
│   ├── ClnrApp.swift          # Main app entry point
│   ├── AppDelegate.swift      # Menu bar & keyboard handling
│   ├── Views/
│   │   ├── ContentView.swift  # Main interface
│   │   ├── SettingsView.swift # Settings panel
│   │   └── HistoryView.swift  # History display
│   ├── Models/
│   │   ├── TextCleaner.swift     # Text processing
│   │   └── ClipboardManager.swift # History management
│   └── Utils/
│       └── UserDefaults+Extensions.swift
```

### Tech Stack
- **Language**: Swift 5.9+
- **UI**: SwiftUI
- **Platform**: macOS 13.0+
- **Frameworks**: AppKit, UserNotifications

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- 🐛 [Report bugs](https://github.com/KoddlyCom/Clnr/issues)
- 💡 [Request features](https://github.com/KoddlyCom/Clnr/discussions)
- ❓ [Ask questions](https://github.com/KoddlyCom/Clnr/discussions)

## Acknowledgments

Built with ❤️ for the macOS community who values privacy and control.