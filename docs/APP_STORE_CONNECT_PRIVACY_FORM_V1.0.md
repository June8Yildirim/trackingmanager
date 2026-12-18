# App Store Connect - Privacy Questionnaire Answers (v1.0)

**Step-by-step guide for filling out the App Privacy section in App Store Connect**

---

## Step 1: Does your app collect data?

**Answer: YES**

Your app collects user-generated content (habits, completions, moods) to provide core functionality.

---

## Step 2: Data Types - Data Linked to User Identity

### Question: "Does your app collect data that is linked to the user's identity?"

**Answer: YES**

Now you need to specify which data types you collect:

---

### Data Type 1: Other User Content

**Select: YES**

**Details:**
- **Purpose:** Select "App Functionality"
- **Is this data linked to the user's identity?** → Select "YES"
- **Is this data used to track the user?** → Select "NO"
- **Is this data collected?** → Select "YES" (already selected)

**What this includes:**
- Habit names, descriptions, categories, types
- Habit completion records (dates, values, status)
- Habit activation records
- Mood entries (mood type, date, notes)
- User notes and comments
- Habit statistics (streaks, completion rates)

---

### Data Type 2: Name

**Select: Data Not Collected**

**Reason:** The app does not request, collect, or use user names. The UserProfile model exists in the code but is never used to collect data from users.

---

### Data Type 3: Email Address

**Select: Data Not Collected**

**Reason:** The app does not request, collect, or use email addresses. The UserProfile model exists in the code but is never used to collect data from users.

---

## Step 3: Data NOT Linked to User Identity

### Question: "Does your app collect data that is NOT linked to the user's identity?"

**Answer: NO**

Your app does not collect any data that is not linked to user identity.

---

## Step 4: Data Used to Track User

### Question: "Does your app use data to track the user?"

**Answer: NO**

Your app does not track users across apps or websites owned by other companies.

---

## Step 5: Data NOT Collected

For all other data types, select **"Data Not Collected"**:

### Health & Fitness
- **Answer:** Data Not Collected
- **Reason:** HealthKit is not used in v1.0

### Location
- **Answer:** Data Not Collected

### Contact Info (other than name/email)
- **Answer:** Data Not Collected

### User Content (other than habits/moods)
- **Answer:** Data Not Collected

### Search History
- **Answer:** Data Not Collected

### Browsing History
- **Answer:** Data Not Collected

### Purchases
- **Answer:** Data Not Collected

### Financial Info
- **Answer:** Data Not Collected

### Sensitive Info
- **Answer:** Data Not Collected

### Other Diagnostic Data
- **Answer:** Data Not Collected

### Performance Data
- **Answer:** Data Not Collected

### Other Data Types
- **Answer:** Data Not Collected (for any other categories)

---

## Summary Table

| Data Type | Collected? | Purpose | Linked to User? | Used for Tracking? |
|-----------|------------|---------|-----------------|-------------------|
| **Other User Content** | ✅ YES | App Functionality | ✅ YES | ❌ NO |
| **Name** | ❌ NO | - | - | - |
| **Email Address** | ❌ NO | - | - | - |
| **Health & Fitness** | ❌ NO | - | - | - |
| **Location** | ❌ NO | - | - | - |
| **Contact Info** | ❌ NO | - | - | - |
| **Search History** | ❌ NO | - | - | - |
| **Browsing History** | ❌ NO | - | - | - |
| **Purchases** | ❌ NO | - | - | - |
| **Financial Info** | ❌ NO | - | - | - |
| **Sensitive Info** | ❌ NO | - | - | - |
| **All Other Types** | ❌ NO | - | - | - |

---

## Visual Guide for App Store Connect Form

### Section 1: Data Collection
```
Does your app collect data?
☑ YES
☐ NO
```

### Section 2: Data Linked to User Identity
```
Does your app collect data linked to user identity?
☑ YES
☐ NO

Which data types?
☑ Other User Content
☐ Name → Data Not Collected
☐ Email Address → Data Not Collected
☐ Health & Fitness → Data Not Collected
☐ Location → Data Not Collected
☐ Contact Info → Data Not Collected
☐ [All others] → Data Not Collected
```

### For Each Selected Data Type (Other User Content, Name, Email):

**Other User Content:**
```
Purpose:
☑ App Functionality
☐ Analytics
☐ Product Personalization
☐ Advertising
☐ Developer Communications
☐ Fraud Prevention
☐ Legal Compliance
☐ Marketing
☐ Other

Is this data linked to the user's identity?
☑ YES
☐ NO

Is this data used to track the user?
☐ YES
☑ NO
```

**Name:**
```
☐ Data Collected
☑ Data Not Collected
```

**Email Address:**
```
☐ Data Collected
☑ Data Not Collected
```

### Section 3: Data NOT Linked to User Identity
```
Does your app collect data NOT linked to user identity?
☐ YES
☑ NO
```

### Section 4: Data Used to Track User
```
Does your app use data to track the user?
☐ YES
☑ NO
```

### Section 5: All Other Data Types
```
For each data type not mentioned above:
☐ Data Collected
☑ Data Not Collected
```

---

## Important Notes

1. **"Other User Content"** is the ONLY data type collected - this covers habits, completions, and moods
2. **Name and Email** are NOT collected - the UserProfile model exists but is never used to collect data
3. **Purpose** should always be "App Functionality" - this is the only valid purpose for your app
4. **Tracking** should always be "NO" - your app does not track users
5. **All other data types** should be marked as "Data Not Collected"

---

## What Apple Will Display

Based on your answers, Apple will show users:

**"Data Linked to You"**
- Other User Content (App Functionality)

**"Data Used to Track You"**
- None

**"Data Not Linked to You"**
- None

**"Data Not Collected"**
- Name
- Email Address
- Health & Fitness
- Location
- Contact Info
- [All other categories]

---

## Final Checklist

Before submitting, verify:

- [ ] Selected "YES" for data collection
- [ ] Selected "Other User Content" → App Functionality, Linked: YES, Tracking: NO
- [ ] Selected "Name" → Data Not Collected
- [ ] Selected "Email Address" → Data Not Collected
- [ ] Selected "NO" for data NOT linked to user identity
- [ ] Selected "NO" for data used to track user
- [ ] Selected "Data Not Collected" for all other categories
- [ ] Privacy Policy URL is provided
- [ ] All information is accurate

---

**Last Updated:** [Current Date]  
**App Version:** 1.0.0  
**Bundle ID:** ca.yildirim.HabitTracking
