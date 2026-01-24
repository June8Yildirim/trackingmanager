# Privacy Policy Website - Setup Instructions

## Files Created

1. **privacy-policy.html** - Complete, ready-to-publish HTML page

## How to Use

### Option 1: Simple Web Hosting

1. **Upload the file:**
   - Upload `privacy-policy.html` to your web hosting
   - Rename it to `privacy-policy.html` or `privacy.html` (depending on your preference)
   - Make sure it's accessible at a public URL

2. **Update placeholders:**
   - Open `privacy-policy.html` in a text editor
   - Replace `[INSERT DATE]` with the current date (e.g., "January 15, 2025")
   - Replace `[INSERT YOUR EMAIL ADDRESS]` with your support email
   - Replace `[INSERT YOUR WEBSITE, IF ANY]` with your website URL (or remove if you don't have one)
   - Replace `[YEAR]` with the current year (e.g., "2025")

3. **Test the page:**
   - Visit the URL in a browser
   - Check that it displays correctly on mobile and desktop
   - Verify all links work

### Option 2: GitHub Pages (Free)

1. **Create a repository:**
   - Create a new GitHub repository (e.g., `habit-tracking-privacy`)
   - Upload `privacy-policy.html` to the repository
   - Rename it to `index.html` (optional, for cleaner URL)

2. **Enable GitHub Pages:**
   - Go to repository Settings → Pages
   - Select main branch as source
   - Your privacy policy will be available at: `https://[your-username].github.io/habit-tracking-privacy/`

3. **Update placeholders:**
   - Edit the file on GitHub
   - Replace all `[INSERT...]` placeholders
   - Commit the changes

### Option 3: Netlify/Vercel (Free)

1. **Create account:**
   - Sign up at netlify.com or vercel.com
   - Connect your GitHub repository or upload the file

2. **Deploy:**
   - The site will be automatically deployed
   - You'll get a URL like: `https://your-site.netlify.app/privacy-policy`

3. **Update placeholders:**
   - Edit the file and redeploy

## Required Updates

Before publishing, you MUST update these placeholders:

1. **`[INSERT DATE]`** → Replace with current date
   - Example: "January 15, 2025"

2. **`[INSERT YOUR EMAIL ADDRESS]`** → Replace with your support email
   - Example: "support@habit-tracking.com"
   - Make sure the email is active and monitored

3. **`[INSERT YOUR WEBSITE, IF ANY]`** → Replace with your website URL
   - Example: "https://habit-tracking.com"
   - Or remove the line if you don't have a website

4. **`[YEAR]`** → Replace with current year
   - Example: "2025"

## App Store Connect

Once your privacy policy is live:

1. Copy the full URL (e.g., `https://your-site.com/privacy-policy.html`)
2. Go to App Store Connect → Your App → App Privacy
3. Paste the URL in the "Privacy Policy URL" field
4. Save

## Customization

### Colors
The page uses Apple's blue color (`#007AFF`). To change:
- Find `#007AFF` in the CSS section
- Replace with your brand color

### Fonts
The page uses system fonts for best compatibility. To change:
- Modify the `font-family` in the CSS section

### Logo/Branding
To add a logo:
- Add an `<img>` tag in the `<header>` section
- Style it in the CSS section

## Testing Checklist

Before submitting to App Store:

- [ ] All placeholders replaced
- [ ] Page loads correctly
- [ ] Mobile responsive (test on phone)
- [ ] All links work
- [ ] Email link works (click to test)
- [ ] Page is accessible (no login required)
- [ ] URL is stable (won't change)
- [ ] HTTPS enabled (required for App Store)

## Example URLs

Good privacy policy URLs:
- ✅ `https://yourdomain.com/privacy-policy`
- ✅ `https://yourdomain.com/privacy`
- ✅ `https://yourdomain.com/privacy-policy.html`
- ✅ `https://your-username.github.io/app-privacy/`

Bad privacy policy URLs:
- ❌ `http://yourdomain.com/privacy` (no HTTPS)
- ❌ `file:///Users/name/privacy.html` (local file)
- ❌ URL that requires login
- ❌ URL that changes frequently

## Support

If you need help:
1. Check that the file is accessible publicly
2. Verify HTTPS is enabled
3. Test the URL in an incognito/private browser window
4. Make sure all placeholders are replaced

---

**Note:** The privacy policy is required by Apple for App Store submission, even if your app doesn't collect much data. Make sure it's live and accessible before submitting your app.
