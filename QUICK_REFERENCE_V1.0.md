# HabitTracking v1.0 - Quick Reference for App Store Submission

## What Data is Collected? (v1.0)

### ✅ Data Collected

1. **User Content (Habits & Completions)**
   - Habit names, descriptions, categories
   - Habit completion records (dates, values, status)
   - Habit statistics (streaks, completion rates)
   - User notes

2. **Mood Data**
   - Daily mood entries
   - Optional mood notes

**Note:** Name and Email are NOT collected - the UserProfile model exists but is never used.

### ❌ Data NOT Collected (v1.0)

- ❌ Health Data (HealthKit not used)
- ❌ Sleep Data (feature not in v1.0)
- ❌ Team/Collaboration Data (feature not in v1.0)
- ❌ Location Data
- ❌ Contact Information
- ❌ Analytics/Tracking Data
- ❌ Advertising Data

---

## App Store Connect Privacy Questionnaire

### Quick Answers

**Does your app collect data?**  
→ **YES**

**Data Linked to User Identity:**
1. **Other User Content** → YES
   - Purpose: App Functionality
   - Linked to User: Yes
   - Used for Tracking: No

2. **Name** → Data Not Collected
   - The app does not request or collect user names

3. **Email Address** → Data Not Collected
   - The app does not request or collect email addresses

**Data NOT Linked to User Identity:**  
→ **NO** (None collected)

**Data Used to Track User:**  
→ **NO** (Not used for tracking)

**Health & Fitness Data:**  
→ **Data Not Collected** (Not in v1.0)

**Location Data:**  
→ **Data Not Collected**

**All Other Categories:**  
→ **Data Not Collected**

---

## Privacy Policy Requirements

### Must Include:
1. ✅ What data is collected (habits, completions, moods, optional name/email)
2. ✅ How data is used (app functionality, optional iCloud sync)
3. ✅ Where data is stored (local device, optional iCloud)
4. ✅ Data sharing (no third-party sharing)
5. ✅ User rights (access, edit, delete)
6. ✅ Contact information

### Use This Template:
→ See `PRIVACY_POLICY_V1.0.md`

---

## Key Points for Submission

### ✅ What You Need:
- [x] Privacy Policy URL (REQUIRED)
- [x] Support URL (REQUIRED)
- [x] App Description (without sleep/team features)
- [x] Screenshots (without sleep/team screens)
- [x] Privacy questionnaire completed

### ❌ What You DON'T Need:
- [x] HealthKit usage descriptions (not in v1.0)
- [x] HealthKit permissions (not in v1.0)
- [x] Sleep tracking screenshots (not in v1.0)
- [x] Team feature screenshots (not in v1.0)

---

## App Description (v1.0 - Updated)

**Remove these sections:**
- ❌ Sleep Integration
- ❌ Team Collaboration

**Keep these sections:**
- ✅ Habit Tracking
- ✅ Mood Tracking
- ✅ Analytics & Reports
- ✅ Streak Tracking
- ✅ iCloud Sync

---

## Files Created for v1.0

1. **DATA_COLLECTION_SUMMARY_V1.0.md** - Complete data collection details
2. **APP_STORE_PRIVACY_V1.0.md** - App Store Connect privacy questionnaire guide
3. **PRIVACY_POLICY_V1.0.md** - Ready-to-use privacy policy template
4. **QUICK_REFERENCE_V1.0.md** - This file (quick answers)

---

## Summary

**Version 1.0 collects:**
- Habits and completions (required for functionality)
- Mood data (optional)

**Version 1.0 does NOT collect:**
- Name (UserProfile model exists but is never used)
- Email (UserProfile model exists but is never used)

**Version 1.0 does NOT:**
- Use HealthKit
- Track sleep
- Support teams
- Share data with third parties
- Track users

**For App Store:**
- Privacy policy required (even without HealthKit)
- Privacy questionnaire: 1 data type (Other User Content only)
- Marked as "App Functionality", "Linked to User: Yes", "Tracking: No"
- Name and Email: "Data Not Collected"

---

**Last Updated:** [Current Date]  
**Version:** 1.0.0
