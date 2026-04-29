## HardyBoysCollector

iOS app to track which **Hardy Boys Mystery Stories (#1–#190)** you own, with **iCloud sync** so your collection stays consistent across devices.

### What it does

- **Collection grid UI**: tap a book to mark it owned/unowned
- **Progress tracking**: see how many you’ve collected out of 190
- **iCloud sync (CloudKit)**: ownership + cached thumbnails sync between devices
- **Cover thumbnails**: automatically downloads covers (when available) and stores them as **small compressed JPEG thumbnails** to save space
- **Manual actions**: long-press a book for actions like **Refetch cover** and an online **book link**

### Cover art note

This repo **does not include copyrighted cover images**. The app optionally fetches cover images from Open Library at runtime and stores a resized + compressed thumbnail in Core Data.

### Requirements

- **Xcode**: 15+ recommended
- **iOS**: iOS 16+ recommended (UI is SwiftUI; CloudKit works best on device)
- **Apple Developer account**: required for CloudKit and TestFlight

### Run locally

1. Open `HardyBoysCollector.xcodeproj` in Xcode
2. In the app target:
   - Set a **unique Bundle Identifier** (reverse-domain, e.g. `com.yourname.HardyBoysCollector`)
   - Enable **Signing** with your paid team
3. Add capabilities:
   - **iCloud** → enable **CloudKit**
   - **Background Modes** → enable **Remote notifications** (required for CloudKit pushes)
4. Ensure `hardy_boys_mystery_stories.json` is included in **Copy Bundle Resources**
5. Run on a device signed into iCloud

### TestFlight

- Product → **Archive**
- **Distribute App** → **App Store Connect** → **Upload**

### Data source

The #1–#190 numbered list is seeded from a published list of Hardy Boys Mystery Stories titles (see `hardy_boys_mystery_stories.json`).

