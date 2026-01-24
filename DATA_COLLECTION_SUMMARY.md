# HabitTracking - Data Collection Summary

This document provides a comprehensive overview of all data collected, stored, and processed by the HabitTracking app.

## Overview

HabitTracking collects **user-generated content** and **optional health data** to provide habit tracking, mood tracking, and sleep tracking functionality. All data is stored **locally on the device** with **optional iCloud synchronization**. The app does **NOT** use third-party analytics, advertising, or data collection services.

---

## 1. Habit Data

### 1.1 Habit Information
**Purpose:** Core functionality for habit tracking

**Data Collected:**
- **Habit Name** (String) - User-provided habit name
- **Description** (String, optional) - User-provided description
- **Category** (Enum) - Habit category (fitness, health, productivity, mindfulness, learning, social, financial, other)
- **Type** (Enum) - Habit type:
  - Boolean (Yes/No)
  - Numeric (quantifiable values)
  - Duration (time-based)
  - Checklist (multiple subtasks)
  - Streak (consecutive days)
  - Periodic (weekly/monthly goals)
- **Target Value** (Int) - Target for completion
- **Unit** (String, optional) - Unit of measurement (e.g., "minutes", "glasses", "steps")
- **Frequency** (Enum) - Daily, Weekly, Monthly, Custom
- **Custom Frequency Days** (Array, optional) - Specific days for custom frequency
- **Monthly Day** (Int, optional) - Specific day of month for monthly habits
- **Status** (Enum) - Active, Paused, Completed, Archived
- **Start Date** (Date) - When habit tracking started
- **End Date** (Date, optional) - When habit tracking ended
- **Notes** (String, optional) - General notes about the habit
- **Color** (String) - Hex color code for visual customization
- **Icon** (String) - SF Symbol name for visual customization
- **Reminder Time** (Date, optional) - Scheduled reminder time
- **Reminder Enabled** (Bool) - Whether reminders are enabled
- **Completed Time** (Int, optional) - Total completed time in seconds (for duration habits)
- **Metadata:**
  - Created At (Date)
  - Updated At (Date)
  - Last Completed Date (Date, optional)

### 1.2 Habit Statistics
**Purpose:** Track progress and provide analytics

**Data Collected:**
- **Current Streak** (Int) - Consecutive days completed
- **Longest Streak** (Int) - Best streak achieved
- **Total Completions** (Int) - Total number of completions
- **Total Attempts** (Int) - Total number of attempts
- **Is Shared** (Bool) - Whether habit is shared with a team
- **Shared Habit ID** (UUID, optional) - Unique ID for shared habit
- **Team ID** (UUID, optional) - ID of team this habit belongs to

**Storage:** Local device (SwiftData) + Optional iCloud sync

---

## 2. Habit Completion Data

**Purpose:** Record when and how habits are completed

**Data Collected:**
- **Completion ID** (UUID) - Unique identifier
- **Date** (Date) - Date and time of completion
- **Value** (Int) - Completion value (for numeric/duration habits)
- **Status** (Enum) - Completion status:
  - Completed
  - Partial
  - Skipped
  - Missed
- **Notes** (String, optional) - User notes about the completion
- **Mood** (Int, optional) - Associated mood value
- **Habit Reference** - Link to parent habit

**Storage:** Local device (SwiftData) + Optional iCloud sync

---

## 3. Habit Activation Data

**Purpose:** Track when habits are started/activated (separate from completion)

**Data Collected:**
- **Activation ID** (UUID) - Unique identifier
- **Date** (Date) - Date and time of activation
- **Status** (Enum) - Activated or Deactivated
- **Habit Reference** - Link to parent habit

**Storage:** Local device (SwiftData) + Optional iCloud sync

---

## 4. Mood Tracking Data

**Purpose:** Track daily moods and correlate with habit performance

**Data Collected:**
- **Mood ID** (UUID) - Unique identifier
- **Mood Date** (Date) - Date of mood entry
- **Mood Type** (Enum) - One of 20 mood types:
  - Positive: Ecstatic, Happy, Content, Productive, Creative, Relaxed, Grateful, Loved, Motivated, Excited, Peaceful
  - Neutral: Neutral, Tired
  - Negative: Anxious, Sad, Angry, Sick, Stressed, Overwhelmed, Lonely
- **Note** (String, optional) - User notes about mood
- **Created At** (Date) - When mood was logged
- **Updated At** (Date, optional) - When mood was last updated

**Storage:** Local device (SwiftData) + Optional iCloud sync

---

## 5. Sleep Tracking Data

**Purpose:** Track sleep patterns and correlate with habits

### 5.1 User-Entered Sleep Data
**Data Collected:**
- **Sleep Record ID** (UUID) - Unique identifier
- **Date** (Date) - Date of sleep record
- **Bedtime** (Date, optional) - When user went to bed
- **Wake Time** (Date, optional) - When user woke up
- **Sleep Duration** (TimeInterval) - Total sleep duration in seconds
- **Quality** (Enum) - Sleep quality rating:
  - Excellent
  - Good
  - Fair
  - Poor
  - Very Poor
- **Notes** (String, optional) - User notes about sleep
- **Times Awakened** (Int) - Number of times awakened
- **Deep Sleep Minutes** (Int, optional) - Deep sleep duration
- **REM Sleep Minutes** (Int, optional) - REM sleep duration
- **Light Sleep Minutes** (Int, optional) - Light sleep duration
- **Created At** (Date)
- **Updated At** (Date)

**Storage:** Local device (SwiftData) + Optional iCloud sync

### 5.2 HealthKit Sleep Data (Optional)
**Purpose:** Automatically import sleep data from Apple Health app

**Data Accessed (Read-Only):**
- **Sleep Analysis Data** from HealthKit:
  - Sleep start times
  - Sleep end times
  - Sleep duration
  - Sleep categories (in bed, asleep, awake)

**Permissions Required:**
- HealthKit read permission for sleep analysis
- User must explicitly grant permission
- User can revoke permission at any time

**Usage:**
- Used solely to automatically populate sleep records in the app
- Data is imported and stored locally in the app
- HealthKit data is NOT transmitted to any external service
- HealthKit data is NOT shared with third parties

**Storage:** 
- HealthKit data remains in Apple Health app
- Imported data stored locally in app (SwiftData) + Optional iCloud sync

---

## 6. Team and Collaboration Data

### 6.1 Team Data
**Purpose:** Enable team-based habit tracking

**Data Collected:**
- **Team ID** (UUID) - Unique identifier
- **Team Name** (String) - Team name
- **Description** (String, optional) - Team description
- **Color** (String) - Hex color code
- **Icon** (String) - SF Symbol name
- **Created At** (Date)
- **Updated At** (Date)

**Storage:** Local device (SwiftData) + Optional iCloud sync

### 6.2 Team Participants
**Purpose:** Track team members and their roles

**Data Collected:**
- **Participant ID** (UUID) - Unique identifier
- **User ID** (UUID) - Reference to user
- **User Name** (String, optional) - Participant name
- **User Email** (String, optional) - Participant email
- **Role** (Enum) - Owner, Admin, or Member
- **Joined At** (Date) - When participant joined
- **Last Active At** (Date, optional) - Last activity timestamp
- **Habit Reference** - Link to shared habit
- **Team Reference** - Link to team

**Storage:** Local device (SwiftData) + Optional iCloud sync

### 6.3 Team Invitations
**Purpose:** Manage team invitations

**Data Collected:**
- **Invitation ID** (UUID) - Unique identifier
- **Invitation Code** (String) - 6-character alphanumeric code for sharing
- **Team ID** (UUID) - Team being invited to
- **Invited By User ID** (UUID, optional) - User who created invitation
- **Invited By User Name** (String, optional) - Name of inviter
- **Invited User Email** (String, optional) - Email of invitee
- **Status** (Enum) - Pending, Accepted, Declined, Expired, Cancelled
- **Created At** (Date)
- **Expires At** (Date, optional) - Expiration date
- **Accepted At** (Date, optional) - When invitation was accepted
- **Team Reference** - Link to team

**Storage:** Local device (SwiftData) + Optional iCloud sync

**Sharing Method:**
- Invitations can be shared via AirDrop or share links
- Invitation codes are generated locally
- No external service used for sharing

---

## 7. User Profile Data

**Purpose:** Optional user identification (currently minimal)

**Data Collected:**
- **User ID** (UUID) - Unique identifier
- **Name** (String, optional) - User name
- **Email** (String, optional) - User email
- **Created At** (Date)
- **Updated At** (Date)

**Note:** User profile is optional and minimal. The app does not require account creation or login.

**Storage:** Local device (SwiftData) + Optional iCloud sync

---

## 8. App Preferences and Settings

**Purpose:** Store user preferences and app configuration

**Data Collected:**
- App theme preferences (light/dark mode)
- Display preferences
- Notification settings (if implemented)
- Other user preferences

**Storage:** Local device (UserDefaults or SwiftData)

---

## 9. Background Task Data

**Purpose:** Enable background synchronization and updates

**Data Processed (Not Stored):**
- Habit streak calculations
- Expired invitation checks
- Data synchronization status

**Background Task Identifier:**
- `ca.yildirim.HabitTracking.refresh`

**Storage:** No persistent storage of background task data

---

## Data Storage and Synchronization

### Local Storage
- **Primary Storage:** SwiftData (local SQLite database)
- **Location:** Device's app sandbox
- **Encryption:** iOS automatic encryption at rest
- **Access:** Only accessible by the app itself

### iCloud/CloudKit Sync (Optional)
- **Service:** Apple CloudKit
- **Container:** `iCloud.ca.yildirim.HabitTracking`
- **Sync Type:** Automatic (if enabled by user)
- **Data Location:** User's personal iCloud account
- **Encryption:** 
  - In transit: TLS/SSL
  - At rest: Apple's iCloud encryption
- **Access Control:** 
  - Only the user's devices with same Apple ID
  - Developer does NOT have access to user's iCloud data
- **User Control:** User can disable iCloud sync in iOS Settings

---

## Data NOT Collected

The app does **NOT** collect:

1. **Location Data** - No GPS or location tracking
2. **Device Information** - No device IDs, advertising IDs, or device identifiers
3. **Analytics Data** - No third-party analytics (Firebase, Google Analytics, etc.)
4. **Advertising Data** - No advertising identifiers or tracking
5. **Biometric Data** - No fingerprint or Face ID data (except standard iOS authentication)
6. **Contact Information** - No access to contacts (except what user manually enters)
7. **Camera/Photos** - No access to camera or photo library
8. **Microphone** - No audio recording
9. **Browsing History** - No web browsing data
10. **Financial Information** - No payment or financial data
11. **Social Media Data** - No social media account access
12. **Third-Party Account Data** - No external account linking

---

## Data Sharing

### No Third-Party Sharing
- **No data sold** to third parties
- **No data shared** with advertisers
- **No data shared** with analytics services
- **No data shared** with marketing companies

### Team Sharing (User-Controlled)
- When users share habits with teams, only the **habit information** they explicitly share is visible to team members
- Team members can see:
  - Shared habit names and details
  - Completion progress for shared habits
  - Team participant information
- Team members **cannot** see:
  - Private habits
  - Personal mood data (unless explicitly shared)
  - Sleep data (unless explicitly shared)
  - Other personal information

### HealthKit Data
- HealthKit data is **read-only**
- HealthKit data is **never shared** with third parties
- HealthKit data is **never transmitted** to external servers
- HealthKit data remains in Apple Health app and local app storage only

---

## Data Retention and Deletion

### Data Retention
- Data is retained as long as the user uses the app
- Data persists until explicitly deleted by the user
- iCloud data persists until deleted from iCloud account

### Data Deletion
- **Delete Individual Items:** Users can delete individual habits, completions, moods, etc. within the app
- **Delete All Data:** Users can delete all app data by:
  1. Deleting the app from their device (removes local data)
  2. Disabling iCloud sync and deleting iCloud data via iOS Settings
- **No Data Retention After Deletion:** Once deleted, data is permanently removed and cannot be recovered

---

## User Rights and Control

### Access
- Users can view all their data within the app
- Users can export their data (feature may be implemented)

### Modification
- Users can edit or update any data they've created
- Users can correct inaccurate data

### Deletion
- Users can delete any data they've created
- Users can delete all app data by deleting the app

### Portability
- Data is stored in standard formats (SwiftData)
- Users can access their data through the app interface

### HealthKit Control
- Users can grant or revoke HealthKit access at any time
- Settings: iOS Settings → Privacy & Security → Health → HabitTracking
- Revoking access stops automatic sleep data import but doesn't delete existing records

### iCloud Control
- Users can enable or disable iCloud sync at any time
- Settings: iOS Settings → [Your Name] → iCloud → HabitTracking
- Disabling sync stops synchronization but doesn't delete local data

---

## Security Measures

### Data Protection
- **iOS Data Protection:** All data is protected by iOS Data Protection API
- **Encryption at Rest:** Automatic encryption when device is locked
- **Encryption in Transit:** TLS/SSL for iCloud sync

### Access Control
- **App Sandboxing:** App data is isolated in app sandbox
- **No External Access:** No external services can access app data
- **User Authentication:** Standard iOS authentication (Face ID, Touch ID, passcode)

### CloudKit Security
- **Apple's Infrastructure:** Uses Apple's secure CloudKit infrastructure
- **End-to-End Encryption:** Data encrypted in transit and at rest
- **No Developer Access:** Developer cannot access user's iCloud data

---

## Compliance

### Privacy Regulations
- **GDPR (EU):** Complies with General Data Protection Regulation principles
- **CCPA (California):** Complies with California Consumer Privacy Act principles
- **COPPA (Children):** App is not intended for children under 13

### Apple Guidelines
- **App Store Guidelines:** Complies with Apple App Store Review Guidelines
- **HealthKit Guidelines:** Complies with HealthKit privacy and usage guidelines
- **CloudKit Guidelines:** Complies with CloudKit terms of service

---

## Summary

### What Data is Collected?
1. **Habit data** (names, descriptions, schedules, completions)
2. **Mood data** (daily mood entries with optional notes)
3. **Sleep data** (user-entered and optional HealthKit import)
4. **Team data** (team information, participants, invitations)
5. **User profile** (optional name and email)

### How is Data Used?
- To provide core app functionality
- To generate reports and analytics
- To synchronize data across user's devices (if iCloud enabled)
- To enable team collaboration features

### Where is Data Stored?
- **Primary:** Local device (SwiftData)
- **Optional:** User's iCloud account (CloudKit)

### Who Has Access?
- **User:** Full access to their own data
- **Team Members:** Access only to explicitly shared habits
- **Developer:** No access to user data
- **Third Parties:** No access to any data

### Data Sharing?
- **No third-party sharing**
- **No advertising use**
- **No analytics services**
- **Team sharing is user-controlled**

---

**Last Updated:** [Current Date]  
**App Version:** 1.0.0  
**Bundle ID:** ca.yildirim.HabitTracking
