# Clnr - Product Requirements Document (PRD)

## 1. Executive Summary

**Product Name:** Clnr (pronounced "Cleaner")  
**Version:** 1.0.0  
**Platform:** macOS (Menu Bar Application)  
**Target Release:** Q1 2026  
**Distribution:** GitHub (Open Source / Direct Download)  
**Developer:** Koddly

### Overview
Clnr is a lightweight macOS menu bar utility that cleans HTML formatting, tracking parameters, and unwanted formatting from clipboard content on-demand. It provides seamless clipboard management with intelligent keyboard shortcuts and maintains an optional history of cleaned items.

### Value Proposition
- **Privacy First:** Only cleans when YOU want - no automatic monitoring of all your copies
- **Time Saver:** Quick keyboard shortcut (⌘C+C) for instant cleaning without opening the app
- **Full Control:** Choose what gets saved to history - shortcut cleaning is temporary, manual copying saves to history
- **Zero Configuration:** Works out of the box with smart defaults
- **100% Local:** No internet connection required, no data sent to servers
- **Lightweight:** Minimal memory footprint, runs silently in menu bar
- **Non-Intrusive:** Single ⌘C works exactly as normal - only multiple presses trigger cleaning

---

## 2. Problem Statement

### User Pain Points
1. **HTML Pollution:** Copying text from websites includes unwanted HTML tags, CSS styles, and JavaScript code
2. **Tracking Parameters:** URLs contain privacy-invasive tracking parameters (utm_*, fbclid, gclid)
3. **Formatting Issues:** Inconsistent line breaks, excessive whitespace, and formatting artifacts
4. **Manual Workflow:** Users must paste into plain text editors first, then copy again
5. **Lost Productivity:** Repetitive cleaning process interrupts workflow
6. **Privacy Concerns:** Don't want every clipboard action monitored or stored automatically
7. **Control Issues:** Want to decide when and what gets cleaned, not automatic for everything

### Target Users
- **Content Creators:** Bloggers, writers copying research material
- **Developers:** Copying code snippets and documentation
- **Students:** Taking notes from online sources
- **Business Professionals:** Creating clean documents and emails
- **Privacy-Conscious Users:** Anyone wanting to remove tracking parameters

---

## 3. Product Goals & Success Metrics

### Primary Goals
1. Reduce clipboard cleaning time from 30+ seconds to instant (< 1 second)
2. Achieve 95%+ user satisfaction rating in App Store
3. Maintain < 50MB memory footprint
4. Process clipboard content in < 100ms

### Success Metrics (6 months post-launch)
- **Downloads:** 10,000+ installs from GitHub releases
- **GitHub Stars:** 500+ stars
- **Active Users:** 60% DAU/MAU ratio
- **GitHub Issues:** < 5 open critical bugs
- **Community:** 50+ contributors/discussions
- **Usage:** Average 20+ clipboard cleanings per user per day

### Key Performance Indicators (KPIs)
- Average response time for clipboard cleaning
- Crash-free session rate (target: 99.9%)
- GitHub release download count
- Community engagement (issues, PRs, discussions)

---

## 4. Feature Requirements

### 4.1 Core Features (MVP)

#### F1: Manual Trigger Clipboard Cleaning
**Priority:** P0 (Critical)

**Description:**  
Monitors for specific keyboard combination (Command+C pressed multiple times in quick succession) to trigger manual clipboard cleaning. Does NOT automatically clean on every copy action.

**User Story:**  
*"As a user, I want to intentionally trigger clipboard cleaning by pressing Command+C multiple times so I have full control over when cleaning happens."*

**Acceptance Criteria:**
- Detects configurable number of Command+C presses (default: 2)
- Triggers ONLY when user intentionally presses Command+C multiple times within 0.5 seconds
- Does NOT interfere with normal copy operations
- Cleans clipboard content only when triggered
- Replaces clipboard with cleaned version ONLY when manually triggered
- Shows notification (if enabled) only when cleaning is triggered
- Processing time < 100ms
- Normal Command+C (single press) works exactly as system default

**Technical Requirements:**
- Global keyboard event monitoring
- Timer-based command counting with reset
- NSPasteboard read/write on trigger only
- UserDefaults for configuration
- No automatic monitoring of clipboard changes

---

#### F2: HTML & Formatting Removal
**Priority:** P0 (Critical)

**Description:**  
Strips HTML tags, CSS styles, JavaScript, and unwanted formatting from text.

**User Story:**  
*"As a user, I want to remove all HTML and formatting from copied text so I get clean, readable content."*

**Acceptance Criteria:**
- Removes all HTML tags (configurable: keep basic tags)
- Strips CSS styles and inline styling
- Removes JavaScript code blocks
- Decodes HTML entities (&nbsp;, &amp;, etc.)
- Preserves plain text content
- Optional: Keep basic tags (h2, ul, ol, li, strong, a)

**Supported Tag Removal:**
- All HTML tags by default
- Optional preservation: h2, ul, ol, li, strong, b, em, i, a, p, br

**HTML Entities Decoded:**
- &nbsp; → space
- &lt; → <
- &gt; → >
- &amp; → &
- &quot; → "
- &hellip; → …

---

#### F3: URL Tracking Parameter Removal
**Priority:** P0 (Critical)

**Description:**  
Automatically removes tracking and analytics parameters from URLs.

**User Story:**  
*"As a privacy-conscious user, I want tracking parameters removed from URLs so my browsing isn't tracked when sharing links."*

**Acceptance Criteria:**
- Removes all UTM parameters (utm_source, utm_medium, utm_campaign, etc.)
- Removes social media tracking (fbclid, gclid, msclkid)
- Removes analytics parameters (_ga, mc_cid, mc_eid)
- Cleans ref parameters
- Maintains URL validity
- Handles multiple parameters correctly

**Tracked Parameters:**
```
utm_source, utm_medium, utm_campaign, utm_term, utm_content
fbclid (Facebook)
gclid (Google)
msclkid (Microsoft)
mc_cid, mc_eid (Mailchimp)
_ga (Google Analytics)
ref (Referrer)
```

**Example:**
```
Before: https://example.com/page?utm_source=twitter&utm_medium=social&fbclid=xyz123
After:  https://example.com/page
```

---

#### F4: Advanced Text Cleaning Options
**Priority:** P1 (High)

**Description:**  
Configurable text cleaning options for fine-tuned control.

**User Story:**  
*"As a user, I want to customize how text is cleaned so I can match my specific workflow needs."*

**Options:**

**4.4.1 Remove Leading Whitespace**
- Removes spaces/tabs at beginning of each line
- Default: Enabled
- Use case: Code snippets, indented text

**4.4.2 Fix Line Breaks**
- Joins lines broken mid-sentence
- Logic: No ending punctuation + lowercase continuation
- Default: Enabled
- Use case: PDF text, formatted articles

**4.4.3 Normalize Newlines**
- Converts 3+ consecutive newlines to maximum 2
- Default: Enabled
- Use case: Paragraph spacing standardization

**4.4.4 Remove Trailing Newlines**
- Removes whitespace/newlines after last character
- Default: Enabled
- Use case: Clean text endings

**Acceptance Criteria:**
- Each option independently toggleable
- Settings persist across sessions
- Changes apply to both manual and automatic cleaning
- Real-time preview in main window

---

#### F5: Menu Bar Interface
**Priority:** P0 (Critical)

**Description:**  
Always-accessible menu bar icon with popover interface.

**User Story:**  
*"As a user, I want quick access from the menu bar so I can clean text without switching applications."*

**Acceptance Criteria:**
- Icon visible in menu bar at all times
- Single click opens popover
- Popover displays main interface
- Click outside closes popover
- Icon uses system symbol (SF Symbols)
- Follows macOS design guidelines

**Interface Components:**
- Menu bar icon: `text.alignleft`
- Popover width: 450px
- Popover height: 520px
- Header with app name and controls
- Input/output text areas
- Action buttons
- Settings access

---

#### F6: Manual Cleaning Interface
**Priority:** P0 (Critical)

**Description:**  
User interface for manual text cleaning with preview.

**User Story:**  
*"As a user, I want to manually paste and clean text so I can preview results before copying."*

**Acceptance Criteria:**
- "Get & Clean" button fetches from clipboard
- Real-time cleaning preview
- "Copy" button saves to clipboard
- Character count display
- Monospaced font for better readability
- Clear visual separation between input/output

**UI Elements:**
- Raw Text area (120px height)
- Cleaned Text area (120px height)
- Action buttons (Get & Clean, Copy)
- Character counters
- Toggle for basic HTML preservation
- Info banner for keyboard shortcut

---

#### F7: Clipboard History (Optional)
**Priority:** P1 (High)

**Description:**  
Optionally maintains history of cleaned clipboard items for later access. History is ONLY populated when user manually copies cleaned items, not automatically.

**User Story:**  
*"As a user, I want to optionally save my cleaned items to history so I can access them later, but only items I explicitly clean and copy."*

**Acceptance Criteria:**
- Stores last 50 cleaned items ONLY when user clicks "Copy" button in manual interface
- Does NOT automatically store items cleaned via Command+C+C shortcut
- Displays timestamp for each item
- One-click copy to clipboard
- "Clear All" functionality
- Can be disabled in settings
- Persists across app restarts (if enabled)
- Shows preview of each item (3 lines)
- History only grows when user explicitly copies from the app interface

**History Item Display:**
- Preview text (truncated to 3 lines)
- Relative timestamp ("Just now", "5 min ago", "2 hours ago")
- Copy button
- Monospaced font
- Character count

**Storage:**
- Local only (UserDefaults)
- Maximum 50 items
- Automatically removes oldest
- Can be completely disabled
- Only stores when user clicks "Copy" in main interface

**Important Behavior:**
- ⌘C+C shortcut: Cleans clipboard but does NOT add to history
- Manual "Copy" button: Cleans AND adds to history (if history enabled)
- User has full control over what gets saved

---

#### F8: Settings & Preferences
**Priority:** P1 (High)

**Description:**  
Comprehensive settings panel for customizing app behavior.

**User Story:**  
*"As a user, I want to configure the app to match my workflow so I have full control over its behavior."*

**Settings Categories:**

**8.1 Activation Settings**
- Number of copy-actions (⌘+C): Stepper 1-5 (default: 2)
- Description: "Minimum times you have to copy before we clean formatting"

**8.2 Notification Settings**
- Show notification: Toggle (default: ON)
- Description: "Show a notification each time PureText is activated"

**8.3 Window Settings**
- Show main window on start: Toggle (default: OFF)
- Description: "Show the main window when the application starts up"

**8.4 History Settings**
- Keep clipboard history: Toggle (default: ON)
- Description: "Save cleaned items to history when using 'Copy' button in main interface"
- Note: "History is NOT saved when using ⌘C+C shortcut - only manual copies"

**8.5 Startup Settings**
- Autostart: System settings link
- Description: "Automatically start PureText when the computer starts up"
- Links to macOS Login Items

**8.6 Text Cleaning Settings**
- All options from F4 (toggles with persistence)

**8.7 About Section**
- App icon and name
- Version number
- Copyright information
- "Check for Updates" button

**Acceptance Criteria:**
- All settings persist across restarts
- Changes apply immediately
- Clear descriptions for each option
- Organized in logical groups
- Scrollable interface
- Back button to main view

---

### 4.2 Technical Requirements

#### T1: Performance Requirements
- Clipboard cleaning: < 100ms
- App launch time: < 2 seconds
- Memory usage: < 50MB
- CPU usage (idle): < 1%
- CPU usage (active): < 10%

#### T2: Compatibility Requirements
- **Minimum:** macOS 13.0 (Ventura)
- **Recommended:** macOS 14.0+ (Sonoma)
- **Architecture:** Universal Binary (Apple Silicon + Intel)
- **Frameworks:** SwiftUI, AppKit

#### T3: Security & Privacy Requirements
- No App Sandbox required (distributed outside App Store)
- Hardened Runtime enabled
- Code signing with Developer ID
- Notarization for macOS Gatekeeper
- No network access required
- No data collection
- All processing local
- Privacy manifest included

#### T4: Data Storage
- **UserDefaults:** Settings and preferences
- **UserDefaults:** Clipboard history (JSON encoded)
- **No iCloud:** All data local only
- **No analytics:** No usage tracking

---

## 5. User Experience (UX) Requirements

### 5.1 User Flows

#### Flow 1: Manual Trigger Cleaning (Primary)
```
1. User copies text with ⌘C (normal system copy)
2. User presses ⌘C again within 0.5s (configurable count, default: 2)
3. App detects intentional multiple presses
4. App reads current clipboard content
5. App cleans clipboard content
6. App replaces clipboard with cleaned version
7. [Optional] Notification appears: "Clipboard cleaned!"
8. User pastes cleaned content with ⌘V
9. History is NOT updated (shortcut cleaning is temporary)

Note: Single ⌘C works exactly as macOS default - no interference
```

#### Flow 2: Manual Cleaning with History Save
```
1. User clicks menu bar icon
2. Popover opens
3. User clicks "Get & Clean"
4. App fetches clipboard content
5. App displays raw text in input area
6. App automatically cleans and shows in output area
7. User reviews cleaned text
8. User clicks "Copy"
9. Cleaned text copied to clipboard
10. [Only if history enabled] Item added to history
11. User can now paste or access from history later
```

#### Flow 3: History Access
```
1. User clicks menu bar icon
2. Popover opens
3. User clicks history icon
4. History view displays
5. User sees list of cleaned items
6. User clicks copy button on desired item
7. Item copied to clipboard
8. User can return to main view or close popover
```

#### Flow 4: Settings Configuration
```
1. User clicks menu bar icon
2. Popover opens
3. User clicks settings icon (or ⌘,)
4. Settings view displays
5. User adjusts preferences
6. Changes save automatically
7. User returns to main view
```

### 5.2 Design Principles
- **Minimalist:** Clean, uncluttered interface
- **Native:** Follow macOS Human Interface Guidelines
- **Accessible:** Support VoiceOver and keyboard navigation
- **Responsive:** Instant feedback on all actions
- **Unobtrusive:** Silent operation, minimal notifications

### 5.3 Visual Design
- **Color Scheme:** System colors (adapts to light/dark mode)
- **Typography:** SF Pro (system font)
- **Icons:** SF Symbols
- **Spacing:** Consistent 8px grid
- **Corners:** 8px border radius for cards
- **Shadows:** Subtle for depth

---

## 6. Non-Functional Requirements

### 6.1 Reliability
- **Uptime:** 99.9% crash-free sessions
- **Error Handling:** Graceful degradation on failures
- **Data Loss Prevention:** History saved immediately
- **Recovery:** Automatic restart on crash

### 6.2 Usability
- **Learning Curve:** < 2 minutes to understand
- **Documentation:** In-app tooltips and help text
- **Accessibility:** Full VoiceOver support
- **Keyboard Shortcuts:** All features accessible via keyboard

### 6.3 Maintainability
- **Code Quality:** Swift best practices
- **Modularity:** Separation of concerns
- **Testing:** Unit tests for core functionality
- **Logging:** Debug logs for troubleshooting

### 6.4 Scalability
- **History Size:** Optimized for 50 items
- **Regex Performance:** Optimized patterns
- **Memory Management:** Automatic cleanup
- **Future Features:** Extensible architecture

---

## 7. Distribution & Release Strategy

### 7.1 GitHub Release Information

**Repository:** https://github.com/koddlycom/clnr

**License:** MIT License (Open Source)

**Distribution Channels:**
1. **GitHub Releases** (Primary)
   - Direct .dmg download
   - Homebrew cask (optional)
   - Auto-update mechanism via GitHub API

2. **Website:** https://clnr.dev
   - Download page
   - Documentation
   - Feature showcase
   - Support information

**Release Assets:**
- `Clnr-1.0.0.dmg` - Universal Binary installer
- `Clnr-1.0.0-arm64.dmg` - Apple Silicon only
- `Clnr-1.0.0-x86_64.dmg` - Intel only
- `CHANGELOG.md` - Version history
- `README.md` - Installation and usage guide

### 7.2 Installation Methods

**Method 1: Direct Download**
```bash
# Download from GitHub Releases
https://github.com/koddlycom/clnr/releases/latest

# Mount DMG and drag to Applications
```

**Method 2: Homebrew (Optional)**
```bash
brew install --cask clnr
```

**Method 3: Build from Source**
```bash
git clone https://github.com/koddlycom/clnr.git
cd clnr
open Clnr.xcodeproj
# Build in Xcode
```

### 7.3 Code Signing & Notarization

**Requirements:**
- Apple Developer ID certificate
- Notarization via Apple notary service
- Hardened Runtime enabled
- Secure timestamp

**Notarization Process:**
```bash
# Sign the app
codesign --deep --force --verify --verbose \
  --sign "Developer ID Application: Koddly" \
  --options runtime \
  Clnr.app

# Create DMG
hdiutil create -volname "Clnr" -srcfolder Clnr.app -ov -format UDZO Clnr.dmg

# Notarize
xcrun notarytool submit Clnr.dmg \
  --apple-id "your-email@koddly.com" \
  --team-id "TEAM_ID" \
  --wait

# Staple
xcrun stapler staple Clnr.dmg
```

### 7.4 Auto-Update Mechanism

**Update Check:**
- Check GitHub Releases API on app launch
- Weekly background check (if enabled)
- User can manually check via Settings

**Update Flow:**
```swift
// Check for updates
GET https://api.github.com/repos/koddlycom/clnr/releases/latest

// Compare version
if remoteVersion > currentVersion {
    // Show update dialog
    // Download new DMG
    // Prompt to install
}
```

### 7.5 Website Content (clnr.dev)

**Homepage:**
```
Clean Your Clipboard, Keep Your Privacy

Clnr removes HTML, tracking parameters, and unwanted formatting 
from your clipboard with a simple keyboard shortcut.

[Download for macOS] [View on GitHub] [Documentation]

✓ Free & Open Source
✓ No tracking or data collection  
✓ 100% local processing
✓ Lightweight & fast
```

**Features Page:**
- Feature descriptions with screenshots
- Video demonstrations
- Use cases
- Comparison with alternatives

**Documentation:**
- Installation guide
- Usage tutorial
- Keyboard shortcuts
- Settings explanation
- Troubleshooting
- FAQ

**Support:**
- GitHub Issues link
- Community discussions
- Email: support@clnr.dev
- Contributing guidelines

### 7.6 GitHub Repository Structure

```
koddlycom/clnr/
├── README.md                   # Project overview
├── CHANGELOG.md               # Version history
├── LICENSE                    # MIT License
├── CONTRIBUTING.md            # Contribution guide
├── CODE_OF_CONDUCT.md         # Community guidelines
├── .github/
│   ├── workflows/
│   │   ├── build.yml          # CI/CD pipeline
│   │   └── release.yml        # Release automation
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.md
│   │   └── feature_request.md
│   └── PULL_REQUEST_TEMPLATE.md
├── Clnr/                      # Source code
│   ├── ClnrApp.swift
│   ├── AppDelegate.swift
│   └── ...
├── ClnrTests/                 # Unit tests
├── docs/                      # Documentation
│   ├── installation.md
│   ├── usage.md
│   └── development.md
├── assets/                    # Marketing assets
│   ├── screenshots/
│   ├── icons/
│   └── demo-video.mp4
└── scripts/                   # Build scripts
    ├── build.sh
    ├── sign.sh
    └── notarize.sh
```

### 7.7 README.md Template

```markdown
# Clnr

> Clean HTML, tracking parameters, and formatting from your clipboard

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub release](https://img.shields.io/github/release/koddlycom/clnr.svg)](https://github.com/koddlycom/clnr/releases)
[![Downloads](https://img.shields.io/github/downloads/koddlycom/clnr/total.svg)](https://github.com/koddlycom/clnr/releases)

## Features

- 🚀 **Quick cleaning** with ⌘C+C keyboard shortcut
- 🔒 **Privacy first** - no automatic monitoring
- 🧹 **Removes** HTML, CSS, JavaScript, UTM parameters
- 📋 **Optional history** for manual copies
- ⚙️ **Customizable** text cleaning options
- 💻 **Native macOS** menu bar app

## Installation

### Download

Download the latest version from [Releases](https://github.com/koddlycom/clnr/releases/latest)

### Homebrew

```bash
brew install --cask clnr
```

## Usage

1. Copy text with ⌘C (works normally)
2. Press ⌘C again quickly
3. Your clipboard is now cleaned!

## Screenshots

[Add screenshots here]

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md)

## License

MIT © [Koddly](https://github.com/koddlycom)

## Support

- 🐛 [Report bugs](https://github.com/koddlycom/clnr/issues)
- 💡 [Request features](https://github.com/koddlycom/clnr/discussions)
- 📧 Email: support@clnr.dev
- 🌐 Website: https://clnr.dev
```

### 7.8 Marketing & Promotion

**Launch Channels:**
1. **Product Hunt** - Launch day submission
2. **Hacker News** - "Show HN: Clnr - Clean your clipboard"
3. **Reddit** - r/macapps, r/MacOS, r/productivity
4. **Twitter/X** - Developer & productivity communities
5. **macOS Blogs** - Submit to MacStories, 9to5Mac, etc.

**Press Kit:**
- App icon (various sizes)
- Screenshots (light/dark mode)
- Demo video (30 seconds)
- Feature list
- Company info (Koddly)
- Contact information

---

## 8. App Store Requirements (For Future Reference)

> **Note:** Initial release will be via GitHub. App Store submission is planned for v2.0.

### 8.1 Listing Information (If/When Submitted to App Store)

**App Name:** Clnr - Clipboard Cleaner

**Subtitle:** Clean HTML & Tracking from Text

**Category:** Productivity / Utilities

**Keywords:**
```
clipboard cleaner, clnr, text cleaner, html stripper, utm remover, 
paste clean, copy clean, formatting, productivity, menu bar, utility
```

**Description (English):**
```
Clean HTML, formatting, and tracking parameters from your clipboard when YOU want it.

KEY PRINCIPLE: You Control When Cleaning Happens
• Single ⌘C works exactly as normal macOS copy
• Press ⌘C twice quickly (⌘C+C) to clean the text you just copied
• No automatic monitoring of every clipboard action
• No data stored unless you explicitly save it

FEATURES:
• Manual trigger with ⌘C+C keyboard shortcut
• Remove all HTML, CSS, and JavaScript
• Strip tracking parameters (UTM, fbclid, etc.)
• Keep basic HTML tags (optional)
• Optional clipboard history (only for items you manually save)
• Advanced text cleaning options
• 100% local processing
• Zero automatic data collection
• Lightweight menu bar app

PERFECT FOR:
✓ Privacy-conscious users who want control
✓ Content creators and writers
✓ Developers and students
✓ Business professionals
✓ Anyone who wants clean text on-demand

HOW IT WORKS:
1. Copy text normally with ⌘C (works exactly as before)
2. Press ⌘C again quickly (within 0.5s)
3. Get clean, formatted text instantly!
4. Paste anywhere with ⌘V

PRIVACY & CONTROL FIRST:
• Only cleans when you trigger it (⌘C+C)
• All processing happens locally
• No internet connection required
• No automatic monitoring of your clipboard
• History only saves items you explicitly copy from the app
• Single ⌘C works exactly as macOS default - zero interference

CUSTOMIZABLE:
• Number of copy actions to trigger (default: 2)
• Text cleaning options
• Notification preferences
• Optional history (on/off)
• Basic HTML preservation
```

**Description (Turkish):**
```
İstediğiniz zaman panonuzdaki HTML, formatlama ve izleme parametrelerini temizleyin.

ANA PRENSİP: Temizleme Ne Zaman Olacağına Siz Karar Verirsiniz
• Tek ⌘C normal macOS kopyalama gibi çalışır
• ⌘C'ye iki kez hızlıca basın (⌘C+C) ve kopyaladığınız metin temizlensin
• Her pano işleminde otomatik izleme yok
• Açıkça kaydetmediğiniz sürece veri saklanmaz

ÖZELLİKLER:
• ⌘C+C klavye kısayolu ile manuel tetikleme
• Tüm HTML, CSS ve JavaScript'i kaldırma
• İzleme parametrelerini silme (UTM, fbclid, vb.)
• Temel HTML etiketlerini koruma (isteğe bağlı)
• İsteğe bağlı pano geçmişi (sadece manuel kaydettiğiniz öğeler)
• Gelişmiş metin temizleme seçenekleri
• %100 yerel işleme
• Sıfır otomatik veri toplama
• Hafif menü çubuğu uygulaması

KİMLER İÇİN:
✓ Kontrolü seven gizlilik odaklı kullanıcılar
✓ İçerik oluşturucular ve yazarlar
✓ Geliştiriciler ve öğrenciler
✓ İş profesyonelleri
✓ İstediğinde temiz metin isteyen herkes

NASIL ÇALIŞIR:
1. Normal olarak ⌘C ile metin kopyalayın (eskisi gibi)
2. Hızlıca tekrar ⌘C'ye basın (0.5 saniye içinde)
3. Anında temiz, biçimlendirilmiş metin alın!
4. ⌘V ile istediğiniz yere yapıştırın

GİZLİLİK VE KONTROL ÖNCELİKLİ:
• Sadece siz tetiklediğinizde temizler (⌘C+C)
• Tüm işlemler yerel olarak gerçekleşir
• İnternet bağlantısı gerektirmez
• Panonuz otomatik izlenmez
• Geçmiş sadece uygulamadan açıkça kopyaladığınız öğeleri kaydeder
• Tek ⌘C macOS varsayılanı gibi çalışır - sıfır müdahale

ÖZELLEŞTİRİLEBİLİR:
• Tetikleme için kopyalama sayısı (varsayılan: 2)
• Metin temizleme seçenekleri
• Bildirim tercihleri
• İsteğe bağlı geçmiş (açık/kapalı)
• Temel HTML koruma
```

### 8.2 Screenshots Requirements
- **Count:** 3-5 screenshots
- **Sizes:** 
  - 2880 x 1800 (Retina)
  - 1440 x 900 (Standard)
- **Content:**
  1. Main interface showing before/after
  2. History view with items
  3. Settings panel
  4. Menu bar integration
  5. Notification example

### 8.3 App Preview Video (Optional)
- **Duration:** 15-30 seconds
- **Format:** MP4, H.264
- **Content:**
  - Show copy-paste workflow
  - Demonstrate automatic cleaning
  - Highlight key features

### 8.4 Pricing
- **Model:** Free (with optional tip jar for future version)
- **In-App Purchases:** None (v1.0)
- **Future:** Consider "Pro" features in v2.0

### 8.5 Age Rating
- **Rating:** 4+ (No objectionable content)

---

## 9. Technical Architecture

### 9.1 Technology Stack
```
Language:     Swift 5.9+
UI Framework: SwiftUI
Platform:     macOS 13.0+
Build Tool:   Xcode 15+
Package Mgr:  Swift Package Manager
```

### 8.2 Key Components

**AppDelegate**
- Manages app lifecycle
- Menu bar status item
- Global keyboard monitoring
- Popover management

**ContentView**
- Main interface
- Input/output text areas
- Settings view
- History view

**ClipboardManager**
- History management (optional)
- Local storage (UserDefaults)
- Thread-safe operations
- Only stores when user explicitly copies from main interface
- Does NOT automatically store shortcut-triggered cleanings

**TextCleaner**
- HTML stripping
- UTM parameter removal
- Text normalization
- Regex operations

### 8.3 Data Models
```swift
struct ClipboardItem {
    id: UUID
    text: String
    timestamp: Date
}

struct Settings {
    keepHTMLPreference: Bool
    removeLeadingWhitespace: Bool
    fixLineBreaks: Bool
    normalizeNewlines: Bool
    removeTrailingNewlines: Bool
    numberOfCopyActions: Int
    showNotification: Bool
    showMainWindowOnStart: Bool
    keepHistory: Bool
}
```

### 9.2 File Structure
```
Clnr/
├── ClnrApp.swift              # Main entry point
├── AppDelegate.swift          # App lifecycle & events
├── Views/
│   ├── ContentView.swift      # Main interface
│   ├── HistoryView.swift      # History display
│   ├── SettingsView.swift     # Settings panel
│   └── Components/
│       └── HistoryRow.swift   # History item row
├── Models/
│   ├── ClipboardManager.swift # History management
│   └── TextCleaner.swift      # Text processing
├── Utils/
│   └── UserDefaults+Ext.swift # Settings persistence
├── Resources/
│   ├── Assets.xcassets        # Icons & images
│   ├── Info.plist             # App configuration
│   └── PrivacyInfo.xcprivacy  # Privacy manifest
└── Tests/
    └── TextCleanerTests.swift # Unit tests
```

---

## 10. Development Phases

### Phase 1: MVP (4-6 weeks)
**Week 1-2: Core Functionality**
- [ ] Menu bar setup
- [ ] Clipboard monitoring
- [ ] Basic HTML stripping
- [ ] Command+C detection

**Week 3-4: Advanced Features**
- [ ] UTM parameter removal
- [ ] Text cleaning options
- [ ] Settings interface
- [ ] History management

**Week 5-6: Polish & Testing**
- [ ] UI refinement
- [ ] Performance optimization
- [ ] Bug fixes
- [ ] GitHub release preparation

### Phase 2: GitHub Release (1 week)
- [ ] Code signing & notarization
- [ ] Create DMG installer
- [ ] Write documentation (README, Wiki)
- [ ] Prepare website (clnr.dev)
- [ ] Create marketing assets
- [ ] GitHub repository setup
- [ ] Initial release v1.0.0

### Phase 3: Post-Launch (Ongoing)
- [ ] Community feedback collection
- [ ] Bug fixes via GitHub Issues
- [ ] Performance monitoring
- [ ] Feature requests evaluation (GitHub Discussions)
- [ ] Release updates via GitHub Releases

---

## 11. Testing Strategy

### 10.1 Unit Tests
```
✓ HTML stripping accuracy
✓ UTM parameter removal
✓ Text normalization logic
✓ History management (add/remove/clear)
✓ Settings persistence
```

### 10.2 Integration Tests
```
✓ Clipboard read/write
✓ Keyboard event detection
✓ Notification delivery
✓ UserDefaults synchronization
```

### 10.3 User Acceptance Testing
```
✓ Copy-paste workflow
✓ History access
✓ Settings configuration
✓ Menu bar interaction
✓ Keyboard shortcuts
```

### 10.4 Edge Cases
```
✓ Empty clipboard
✓ Very large text (1MB+)
✓ Binary data in clipboard
✓ Special characters (emoji, unicode)
✓ Malformed HTML
✓ Rapid Command+C presses
✓ App restart with history
```

---

## 11. Risks & Mitigations

### Risk 1: Performance with Large Text
**Impact:** High  
**Probability:** Medium  
**Mitigation:**
- Implement text size limits (e.g., 10MB)
- Optimize regex patterns
- Use background processing for large texts
- Show progress indicator for > 1MB

### Risk 2: Code Signing & Notarization
**Impact:** High  
**Probability:** Low  
**Mitigation:**
- Obtain Apple Developer ID certificate
- Test notarization process thoroughly
- Automate signing in build scripts
- Provide installation guide for unsigned builds (for developers)

### Risk 3: Keyboard Event Access
**Impact:** Critical  
**Probability:** Medium  
**Mitigation:**
- Request Accessibility permissions clearly
- Provide fallback manual mode
- Create clear onboarding guide
- Handle permission denial gracefully

### Risk 4: Community Adoption
**Impact:** High  
**Probability:** Medium  
**Mitigation:**
- Create compelling GitHub README
- Produce demo video
- Gather beta tester feedback
- Submit to Product Hunt, Hacker News
- Provide clear value proposition
- Engage with community via GitHub Discussions

### Risk 5: Competition from App Store Apps
**Impact:** Medium  
**Probability:** High  
**Mitigation:**
- Emphasize open source nature
- Highlight privacy benefits (no App Store tracking)
- Offer features not available in sandboxed apps
- Build strong community
- Keep it free and open

---

## 12. Future Enhancements (Post-MVP)

### v1.1 (Q2 2026)
- [ ] Custom regex patterns
- [ ] Import/Export settings
- [ ] Keyboard shortcut customization
- [ ] Dark mode icon variants

### v1.2 (Q3 2026)
- [ ] Cleaning profiles (Quick/Standard/Deep)
- [ ] Smart HTML detection
- [ ] Undo last cleaning
- [ ] Statistics dashboard

### v2.0 (Q4 2026)
- [ ] App Store version (sandboxed)
- [ ] Pro version with advanced features
- [ ] Cloud sync (optional)
- [ ] Team sharing
- [ ] API for other apps
- [ ] Plugin system

---

## 13. Success Criteria

### Launch Success (First 30 Days)
- [ ] 1,000+ downloads from GitHub
- [ ] 100+ GitHub stars
- [ ] < 1% crash rate
- [ ] 10+ community contributions (issues/PRs)

### Growth Success (6 Months)
- [ ] 10,000+ downloads from GitHub
- [ ] 500+ GitHub stars
- [ ] Featured on Product Hunt, Hacker News
- [ ] 50+ active community members

### Community Engagement
- [ ] 90%+ positive feedback on GitHub
- [ ] 85%+ would recommend
- [ ] 80%+ use daily
- [ ] 20+ contributors to codebase

---

## 14. Launch Checklist

### Pre-Launch
- [ ] Code complete and tested
- [ ] Documentation written (README, Wiki, docs/)
- [ ] Website published (clnr.dev)
- [ ] Code signed and notarized
- [ ] DMG installer created
- [ ] GitHub repository public
- [ ] Beta testing complete
- [ ] Marketing assets ready

### Launch Day
- [ ] GitHub Release v1.0.0 published
- [ ] Website live at clnr.dev
- [ ] Submit to Product Hunt
- [ ] Post on Hacker News
- [ ] Share on Twitter/X, Reddit
- [ ] Email newsletter (if applicable)

### Post-Launch
- [ ] Monitor GitHub Issues
- [ ] Respond to community feedback
- [ ] Track download analytics
- [ ] Collect feature requests
- [ ] Plan first update (v1.1)

---

## 15. Appendix

### A. Keyboard Shortcuts
| Shortcut | Action |
|----------|--------|
| ⌘C (multiple) | Clean clipboard |
| Click menu bar | Open/close popover |
| ⌘, | Open settings |
| ⌘Q | Quit app |

### B. File Formats Supported
- Plain text (.txt)
- Rich text (.rtf)
- HTML (.html)
- Markdown (.md)
- Any text-based content

### C. Regex Patterns
```regex
HTML Tags:        <[^>]+>
Style Blocks:     <style[^>]*>.*?</style>
Script Blocks:    <script[^>]*>.*?</script>
UTM Parameters:   [?&](utm_[^&\s]+=[^&\s]+)
Extra Spaces:     [ \t]+
Multiple Lines:   \n{3,}
Mid-sentence:     ([^.!?;:\n])\n([a-z])
```

### D. Contact Information
- **Developer:** [Your Name]
- **Email:** support@puretext.app
- **Website:** https://puretext.app
- **GitHub:** https://github.com/yourusername/puretext

---

## Document History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2024-12-28 | [Your Name] | Initial PRD creation |

---

**Document Status:** ✅ Approved for Development  
**Next Review Date:** 2026-02-01  
**Owner:** Product Team