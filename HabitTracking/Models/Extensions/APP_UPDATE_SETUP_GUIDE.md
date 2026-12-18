//
//  APP_UPDATE_SETUP_GUIDE.md
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-03-20.
//

# App Update Checker Setup Guide

## Overview
This implementation automatically checks for new versions of your app on the App Store and prompts users to update.

## Files Created
1. **AppVersionChecker.swift** - Service that checks for updates
2. **UpdateAvailableView.swift** - UI components for showing update prompts
3. Updated **HabitTrackingApp.swift** - Integrated version checking

## Setup Steps

### 1. Configure Your App Store ID
Open `AppVersionChecker.swift` and replace the placeholder with your actual App Store ID:

```swift
private let appStoreID = "YOUR_APP_STORE_ID" // e.g., "123456789"
```

**How to find your App Store ID:**
- Go to [App Store Connect](https://appstoreconnect.apple.com)
- Select your app
- The ID is in the URL: `https://appstoreconnect.apple.com/apps/YOUR_APP_ID/`
- Or find it in the General Information section

### 2. Usage Options

#### Option A: Automatic Alert (Already Implemented)
The app now automatically checks for updates and shows an alert. This is added in `HabitTrackingApp.swift`:

```swift
.checkForAppUpdates()
```

#### Option B: Custom Banner View
Add a banner at the top of any view:

```swift
struct ContentView: View {
    @State private var showUpdateBanner = true
    
    var body: some View {
        VStack(spacing: 0) {
            UpdateBannerView(isVisible: $showUpdateBanner)
            
            // Your content here
        }
        .task {
            await AppVersionChecker.shared.checkForUpdates()
        }
    }
}
```

#### Option C: Manual Check in Settings
Add a "Check for Updates" button in your settings:

```swift
List {
    Section("App Info") {
        CheckForUpdatesRow()
    }
}
```

### 3. When Updates Are Checked

The app checks for updates in two scenarios:
1. **When the app launches** - via `.checkForAppUpdates()`
2. **When the app becomes active** - via the `scenePhase` change handler

You can modify the frequency by adjusting these checks.

### 4. User Experience

**First Time Alert:**
- When a new version is detected, users see an alert
- They can choose "Update Now" (opens App Store) or "Later"
- The alert won't show again for the same version once dismissed

**Smart Prompting:**
- Users won't be spammed - the alert only shows once per version
- The check happens silently in the background
- No interruption if the app is already up to date

### 5. Testing

#### Test in Development:
Since you won't have version differences during development, you can temporarily modify the version comparison:

```swift
// In AppVersionChecker.swift, temporarily change:
isNewVersionAvailable = true // Force true for testing
```

Or manually test the UI:
```swift
#Preview {
    Text("Test")
        .checkForAppUpdates(forceShow: true)
}
```

#### Test with TestFlight:
1. Upload build 1.0.0 to TestFlight
2. Have testers install it
3. Upload build 1.0.1
4. Testers should see the update prompt

### 6. Customization Options

#### Change Alert Frequency
Modify when checks happen by editing the `scenePhase` handler:

```swift
.onChange(of: scenePhase) { oldPhase, newPhase in
    if newPhase == .active {
        // Only check once per day
        let lastCheck = UserDefaults.standard.object(forKey: "lastUpdateCheck") as? Date
        if lastCheck == nil || Date().timeIntervalSince(lastCheck!) > 86400 {
            Task {
                await AppVersionChecker.shared.checkForUpdates()
            }
            UserDefaults.standard.set(Date(), forKey: "lastUpdateCheck")
        }
    }
}
```

#### Customize Alert Message
Edit the alert in `UpdateAvailableView.swift`:

```swift
.alert("Update Available", isPresented: $showUpdateAlert) {
    Button("Update Now") {
        versionChecker.markUpdatePromptShown()
        versionChecker.openAppStore()
    }
    Button("Later", role: .cancel) {
        versionChecker.markUpdatePromptShown()
    }
} message: {
    Text("Your custom message here")
}
```

#### Force Updates (Require Update)
To force users to update (block app until they update):

```swift
struct ForceUpdateView: View {
    @State private var versionChecker = AppVersionChecker.shared
    @State private var canUseApp = true
    
    var body: some View {
        if canUseApp {
            MainTabView()
                .task {
                    await versionChecker.checkForUpdates()
                    // Check if update is critical
                    if versionChecker.isNewVersionAvailable {
                        // Add your logic to determine if update is mandatory
                        canUseApp = false
                    }
                }
        } else {
            VStack(spacing: 20) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.tint)
                
                Text("Update Required")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Please update to the latest version to continue using the app.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                
                Button {
                    versionChecker.openAppStore()
                } label: {
                    Text("Update Now")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.tint)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
            }
            .padding()
        }
    }
}
```

## Important Notes

1. **App Store Review**: The version checker only works for apps published on the App Store
2. **Testing**: Won't work in simulator/development unless you have an actual App Store listing
3. **Privacy**: This check uses Apple's public iTunes API (no tracking)
4. **Network**: Requires internet connection to check for updates
5. **Platform Support**: Works on iOS and macOS (uses platform-specific URL opening)

## Troubleshooting

**Alert not showing:**
- Make sure your App Store ID is correct
- Check that the app version in Xcode matches your published version
- Verify the app has been approved and is live on the App Store

**Version comparison not working:**
- Ensure your version numbers follow semantic versioning (e.g., 1.0.0, 1.2.3)
- Check the console for debug logs from AppVersionChecker

**URL not opening:**
- Verify the App Store URL in the JSON response is valid
- Check that your app has the necessary URL schemes configured

## Best Practices

1. **Don't check too frequently** - Once per app launch or daily is sufficient
2. **Respect user choice** - Don't spam them with the alert
3. **Provide context** - Include release notes in your alerts
4. **Test thoroughly** - Verify the flow before releasing
5. **Consider update importance** - Not all updates need to prompt users

## Future Enhancements

Consider adding:
- Minimum required version check (force updates for critical security fixes)
- Server-side configuration for update prompting
- Analytics to track update adoption rates
- Different alert styles based on update priority (critical vs. optional)
- Support for beta builds and TestFlight

---

**Questions?** Review the inline documentation in the source files for more details.
