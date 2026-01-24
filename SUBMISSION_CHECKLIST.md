# HabitTracking - Quick Submission Checklist

Use this checklist during your actual App Store submission process.

## Pre-Submission

### Code Preparation
- [ ] Remove `DataSeeder.shared.loadSampleDataIfNeeded()` from production build (line 34 in HabitTrackingApp.swift)
- [ ] Remove or comment out debug print statements
- [ ] Verify all features work on physical device
- [ ] Test iCloud sync
- [ ] Test background tasks
- [ ] **NOT testing:** HealthKit (not in v1.0)
- [ ] **NOT testing:** Sleep tracking (not in v1.0)
- [ ] **NOT testing:** Team features (not in v1.0)

### Xcode Configuration
- [ ] Version: `1.0.0`
- [ ] Build: `1` (increment for each submission)
- [ ] Bundle ID: `ca.yildirim.HabitTracking`
- [ ] Signing: App Store distribution profile
- [ ] Capabilities:
  - [ ] CloudKit (iCloud.ca.yildirim.HabitTracking)
  - [ ] Background Modes (fetch, processing, remote-notification)
  - [ ] **NOT needed:** HealthKit (not in v1.0)

### Info.plist Verification
- [ ] `BGTaskSchedulerPermittedIdentifiers` includes `ca.yildirim.HabitTracking.refresh`
- [ ] `UIBackgroundModes` includes required modes
- [ ] **NOT needed:** HealthKit usage descriptions (not in v1.0)

## App Store Connect Setup

### App Information
- [ ] App name: HabitTracking
- [ ] Subtitle: Build Better Habits Daily
- [ ] Primary category: Health & Fitness
- [ ] Secondary category: Productivity
- [ ] Age rating: 4+

### Content
- [ ] App description (4000 chars max)
- [ ] Promotional text (170 chars max)
- [ ] Keywords (100 chars max)
- [ ] Support URL
- [ ] Privacy policy URL (REQUIRED for HealthKit)

### Screenshots (Required)
- [ ] 6.7" iPhone (1290 x 2796) - 5 screenshots
- [ ] 6.5" iPhone (1242 x 2688) - 5 screenshots
- [ ] 5.5" iPhone (1242 x 2208) - 5 screenshots

### App Preview (Optional)
- [ ] Video file (15-30 seconds)

## Build Submission

### Archive
- [ ] Select "Any iOS Device" or "Generic iOS Device"
- [ ] Product → Archive
- [ ] Wait for archive completion

### Validate
- [ ] Window → Organizer
- [ ] Select archive
- [ ] Validate App
- [ ] Fix any validation errors

### Upload
- [ ] Distribute App
- [ ] App Store Connect
- [ ] Upload
- [ ] Select certificates and profiles
- [ ] Upload complete

### App Store Connect - Version
- [ ] Wait for build processing (10-30 min)
- [ ] Select processed build
- [ ] Add version release notes
- [ ] Complete all required fields
- [ ] Submit for Review

## Critical Items (Must Have)

1. **Privacy Policy URL** - Required for HealthKit apps
2. **Support URL** - Required
3. **Screenshots** - At least one set for each device size
4. **App Description** - Required
5. **Age Rating** - Must complete
6. **Build** - Must be uploaded and processed

## Testing Before Submission

- [ ] Test on physical iPhone (not just simulator)
- [ ] Test HealthKit permission request
- [ ] Test creating and completing habits
- [ ] Test mood tracking
- [ ] Test date navigation
- [ ] Test iCloud sync
- [ ] Test app in background
- [ ] Test app launch and state restoration
- [ ] Test dark mode
- [ ] Test on different screen sizes
- [ ] **NOT testing:** Sleep tracking (not in v1.0)
- [ ] **NOT testing:** Team features (not in v1.0)

## Common Issues to Avoid

- ❌ Don't submit with sample data loading enabled
- ❌ Don't forget privacy policy URL (required even without HealthKit)
- ❌ Don't use placeholder screenshots
- ❌ Don't submit incomplete app information
- ❌ Don't forget to test on physical device
- ❌ Don't mention sleep tracking or team features in app description (not in v1.0)

## After Submission

- [ ] Monitor App Store Connect for status
- [ ] Check email for reviewer questions
- [ ] Be ready to respond within 24 hours
- [ ] If rejected, read feedback carefully and fix issues

---

**Quick Reference:**
- Bundle ID: `ca.yildirim.HabitTracking`
- CloudKit Container: `iCloud.ca.yildirim.HabitTracking`
- Background Task ID: `ca.yildirim.HabitTracking.refresh`
- Minimum iOS: 17.0
