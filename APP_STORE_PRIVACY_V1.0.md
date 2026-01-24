# HabitTracking v1.0 - App Store Privacy Information

**Version:** 1.0.0 (Initial Release)  
**For:** App Store Connect Privacy Questionnaire

This document provides the exact information you need to fill out the App Store Connect privacy questionnaire for version 1.0.

---

## Important Notes

**Features NOT in v1.0:**
- ❌ Sleep Tracking
- ❌ HealthKit Integration
- ❌ Team Collaboration
- ❌ Shared Habits

**This means:**
- No HealthKit permissions required
- No health data collected
- No team/collaboration data
- Simpler privacy questionnaire

---

## App Store Connect Privacy Questionnaire Answers

### 1. Does your app collect data?

**Answer: YES**

The app collects user-generated content (habits, completions, moods) to provide core functionality.

---

### 2. Data Types Collected

#### Data Linked to User Identity

##### A. User Content

**1. Other User Content**
- **Collected:** YES
- **Purpose:** App Functionality
- **Linked to User:** YES
- **Used for Tracking:** NO
- **Data Not Collected:** NO

**What is collected:**
- Habit names, descriptions, categories, types
- Habit completion records (dates, values, status)
- Habit activation records
- Mood entries (mood type, date, optional notes)
- User notes and comments

**Why it's collected:**
- Required for core app functionality (habit tracking, mood tracking)
- Used to generate reports and analytics
- Stored locally and optionally synced via iCloud

**How it's used:**
- Display habits and completions to user
- Calculate streaks and statistics
- Generate reports and visualizations
- Sync across user's devices (if iCloud enabled)

**Privacy Practices:**
- Data stored locally on device
- Optional iCloud sync (user-controlled)
- No third-party sharing
- User can delete all data at any time

---

##### B. Name (Optional)

**2. Name**
- **Collected:** YES (Optional)
- **Purpose:** App Functionality
- **Linked to User:** YES
- **Used for Tracking:** NO
- **Data Not Collected:** NO

**What is collected:**
- Optional user name in user profile

**Why it's collected:**
- Optional field for user identification
- Not required for app functionality

**How it's used:**
- Display user name in app (if provided)
- Stored locally and optionally synced via iCloud

**Privacy Practices:**
- Optional field - user can choose not to provide
- Stored locally on device
- Optional iCloud sync (user-controlled)
- No third-party sharing

---

##### C. Email Address (Optional)

**3. Email Address**
- **Collected:** YES (Optional)
- **Purpose:** App Functionality
- **Linked to User:** YES
- **Used for Tracking:** NO
- **Data Not Collected:** NO

**What is collected:**
- Optional user email in user profile

**Why it's collected:**
- Optional field for user identification
- Not required for app functionality

**How it's used:**
- Stored in user profile (if provided)
- Stored locally and optionally synced via iCloud

**Privacy Practices:**
- Optional field - user can choose not to provide
- Stored locally on device
- Optional iCloud sync (user-controlled)
- No third-party sharing

---

### 3. Data NOT Linked to User Identity

**Answer: NONE**

The app does not collect any data that is not linked to user identity.

---

### 4. Data Used to Track User

**Answer: NO**

The app does not track users across apps or websites owned by other companies.

---

### 5. Data Linked to User Identity (NOT Collected)

Select "Data Not Collected" for all of the following:

- ✅ **Health & Fitness** - Data Not Collected (HealthKit not used in v1.0)
- ✅ **Location** - Data Not Collected
- ✅ **Contact Info** (other than optional name/email) - Data Not Collected
- ✅ **User Content** (other than habits/moods) - Data Not Collected
- ✅ **Search History** - Data Not Collected
- ✅ **Browsing History** - Data Not Collected
- ✅ **Purchases** - Data Not Collected
- ✅ **Financial Info** - Data Not Collected
- ✅ **Sensitive Info** - Data Not Collected
- ✅ **Other User Content** - Already answered above

---

### 6. Data NOT Linked to User Identity (NOT Collected)

Select "Data Not Collected" for all categories.

---

### 7. Data Used to Track User (NOT Collected)

**Answer: NONE** - App does not track users.

---

## Privacy Practices Summary

### Data Collection
- **What:** User-generated content (habits, completions, moods)
- **Why:** Core app functionality
- **How:** Stored locally, optional iCloud sync
- **Who:** Only the user has access

### Data Sharing
- **Third Parties:** NO
- **Advertising:** NO
- **Analytics:** NO
- **Tracking:** NO

### Data Storage
- **Local:** Yes (SwiftData on device)
- **Cloud:** Optional (iCloud/CloudKit, user-controlled)
- **External Servers:** NO

### User Control
- **View Data:** YES (within app)
- **Edit Data:** YES (within app)
- **Delete Data:** YES (delete app or individual items)
- **Export Data:** Not in v1.0 (may be added later)

### Security
- **Encryption:** YES (iOS Data Protection, iCloud encryption)
- **Access Control:** App sandboxing, user authentication
- **Developer Access:** NO (no access to user data)

---

## Required Privacy Policy

You must provide a privacy policy URL that covers:

1. **What data is collected:**
   - Habits, completions, moods
   - Optional name and email

2. **How data is used:**
   - Core app functionality
   - Optional iCloud sync

3. **Data storage:**
   - Local device storage
   - Optional iCloud sync

4. **Data sharing:**
   - No third-party sharing
   - No advertising
   - No analytics

5. **User rights:**
   - Access, edit, delete data
   - Control iCloud sync

6. **Contact information:**
   - Support email or website

---

## Quick Reference Checklist

### Data Collected
- [x] User Content (habits, completions, moods)
- [x] Name (optional)
- [x] Email Address (optional)

### Data NOT Collected
- [x] Health & Fitness Data
- [x] Location Data
- [x] Contact Information (beyond optional name/email)
- [x] Search History
- [x] Browsing History
- [x] Purchases
- [x] Financial Information
- [x] Sensitive Information

### Privacy Practices
- [x] Data linked to user identity: YES
- [x] Data used for tracking: NO
- [x] Third-party sharing: NO
- [x] Advertising use: NO
- [x] Analytics use: NO

---

## App Store Connect Form Filling Guide

### Step 1: Data Collection
1. Select "Yes, we collect data from this app"
2. Select "Data Linked to User Identity"

### Step 2: Data Types
1. **Other User Content**
   - Purpose: App Functionality
   - Linked to User: Yes
   - Used for Tracking: No
   - Data Not Collected: No

2. **Name**
   - Purpose: App Functionality
   - Linked to User: Yes
   - Used for Tracking: No
   - Data Not Collected: No

3. **Email Address**
   - Purpose: App Functionality
   - Linked to User: Yes
   - Used for Tracking: No
   - Data Not Collected: No

### Step 3: Data NOT Linked to User Identity
- Select "No, we do not collect data that is not linked to user identity"

### Step 4: Data Used to Track User
- Select "No, we do not use data for tracking"

### Step 5: Data NOT Collected
- Select "Data Not Collected" for all other categories

### Step 6: Privacy Policy
- Provide your privacy policy URL
- Ensure it covers all collected data types

---

**Last Updated:** [Current Date]  
**App Version:** 1.0.0  
**Bundle ID:** ca.yildirim.HabitTracking
