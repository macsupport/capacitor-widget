# VetDrugs App Integration Guide

This guide is specific to integrating the widget plugin into your VetDrugs app.

---

## ✅ Pre-Integration Checklist

Before installing the widget plugin, verify your environment:

```bash
# Check you're in VetDrugs directory
cd /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs
pwd  # Should show: /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs

# Verify Capacitor is installed
npx cap --version  # Should show Capacitor 7.x or 8.x

# Check existing plugins work
npx cap sync ios  # Should complete without critical errors
```

---

## 📦 Step 1: Install Widget Plugin

```bash
# From VETDrugs directory
npm install file:../Capacitor_plugins/capacitor-widget --legacy-peer-deps

# Sync to iOS
npx cap sync ios
```

**Expected Output:**
```
✔ Copying web assets from www to ios/App/App/public in 123.45ms
✔ Creating capacitor.config.json in ios/App/App in 4.56ms
✔ copy ios in 234.56ms
✔ Updating iOS plugins in 345.67ms
```

**Note:** If you see warnings about other plugins (like PDF share), those are unrelated to the widget plugin and can be ignored if those other plugins are already working in your app.

---

## 🔍 Verify Installation

```bash
# Check plugin was installed
npm list @vetcalculators/capacitor-widget
# Should show: @vetcalculators/capacitor-widget@1.0.0

# Check plugin files exist
ls ../Capacitor_plugins/capacitor-widget/ios/Plugin/
# Should show: RECOVERData.swift, SharedDataManager.swift, etc.
```

---

## 🎯 Step 2: Xcode Setup

### A. Open Project

```bash
npx cap open ios
```

Wait for Xcode to fully load and index the project (this may take 1-2 minutes).

---

### B. Create Widget Extension Target

1. **File → New → Target**
2. Select **Widget Extension** (iOS tab)
3. Configure:
   - **Product Name:** `VetDrugsRECOVERWidget`
   - **Team:** Your development team
   - **Language:** Swift
   - **Uncheck:** "Include Configuration Intent"
4. Click **Finish**
5. When prompted "Activate scheme?", click **Activate**

**Important:** Your Bundle ID should be: `com.vetdrugs.app.RECOVERWidget`

---

### C. Configure App Groups

**For App Target:**
1. Select **App** in project navigator
2. Select **App** target (not VetDrugsRECOVERWidget)
3. **Signing & Capabilities** tab
4. Click **+ Capability** → **App Groups**
5. Click **+** button → Enter: `group.com.vetdrugs.app`
6. Check the box to enable it

**For Widget Target:**
1. Select **VetDrugsRECOVERWidget** target
2. **Signing & Capabilities** tab
3. Click **+ Capability** → **App Groups**
4. Select existing: `group.com.vetdrugs.app`
5. Check the box to enable it

**Verification:** Both targets should show the same App Group checked.

---

### D. Add Plugin Files

**Files to Add to BOTH App and Widget Targets:**

1. Right-click **App** group in project navigator
2. Select **Add Files to "App"...**
3. Navigate to:
   ```
   /Users/macsupport/Downloads/VETCALCULATORS-APP/
   Capacitor_plugins/capacitor-widget/ios/Plugin/
   ```
4. Select:
   - ✅ `RECOVERData.swift`
   - ✅ `SharedDataManager.swift`
5. **Check BOTH targets:**
   - ✅ App
   - ✅ VetDrugsRECOVERWidget
6. Click **Add**

**Files to Add to Widget Target Only:**

1. Right-click **VetDrugsRECOVERWidget** group
2. Select **Add Files to "App"...**
3. Navigate to:
   ```
   /Users/macsupport/Downloads/VETCALCULATORS-APP/
   Capacitor_plugins/capacitor-widget/WidgetExtension/
   ```
4. Select:
   - ✅ `VetDrugsWidget.swift`
   - ✅ `RECOVERWidgetView.swift`
5. **Check ONLY:**
   - ✅ VetDrugsRECOVERWidget
   - ❌ App (uncheck this)
6. Click **Add**

---

### E. Verify File Targets

Click each file in the project navigator and check **Target Membership** in the File Inspector (right panel):

| File | App Target | Widget Target |
|------|-----------|---------------|
| `RECOVERData.swift` | ✅ | ✅ |
| `SharedDataManager.swift` | ✅ | ✅ |
| `VetDrugsWidget.swift` | ❌ | ✅ |
| `RECOVERWidgetView.swift` | ❌ | ✅ |

---

## 🔨 Step 3: Build & Test

### Build the App

1. Select **App** scheme (top of Xcode, near the Run button)
2. Select your **iPhone** (not simulator - widgets work best on real devices)
3. Press **⌘R** or click the **Run** button

**Expected:** App builds and installs successfully on your iPhone.

---

### Add Widget to Home Screen

1. **Long-press** anywhere on your iPhone Home Screen
2. Tap **+** in the top-left corner
3. **Search** for "VetDrugs" or scroll to find it
4. Select **RECOVER CPR** widget
5. Choose size: **Small**, **Medium**, or **Large**
6. Tap **Add Widget**
7. Tap **Done**

**Expected:** Widget appears showing default 25 kg canine with calculated drug doses.

---

### Test Widget Update

In your Xcode debug console, you should see:

```
📱 VetDrugsWidget: Plugin loaded
✅ VetDrugsWidget: Saved RECOVER data - 25.0 kg (canine)
   Calculated 10 drug doses
🔄 VetDrugsWidget: Reloaded all widget timelines
```

On your iPhone, you can test updating the widget:

**Option 1: From JavaScript Console in Xcode:**
```javascript
VetDrugsWidget.updateRECOVERWidget({
  weight: 30.0,
  unit: 'kg',
  species: 'canine'
});
```

**Option 2: Integrate into your app** (see Step 4 below)

Widget should update within 15 seconds on Home Screen showing new calculated doses.

---

## 🔗 Step 4: Optional App Integration

If you want the widget to automatically update when users change weight in your app:

### A. Create Widget Sync Module

```bash
mkdir -p /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs/src/js/widget
touch /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs/src/js/widget/widget-sync.js
```

Add this code:

```javascript
// src/js/widget/widget-sync.js
import { VetDrugsWidget } from '@vetcalculators/capacitor-widget';
import { Capacitor } from '@capacitor/core';

/**
 * Update RECOVER widget with current patient weight
 * Call this whenever weight changes in the app
 */
export async function updateRecoverWidget(weight, unit = 'kg', species = 'canine') {
  // Skip on web
  if (!Capacitor.isNativePlatform()) {
    return;
  }

  try {
    await VetDrugsWidget.updateRECOVERWidget({
      weight: weight,
      unit: unit,
      species: species
    });
    console.log('✅ RECOVER widget updated:', weight, unit, species);
  } catch (error) {
    // Widget may not be added to Home Screen - that's OK
    console.log('⚠️ Widget update failed (user may not have added widget):', error);
  }
}
```

---

### B. Call from Weight Input Handler

Find where weight changes in your app (probably `src/pages/home.svelte` or similar):

```javascript
import { updateRecoverWidget } from '../js/widget/widget-sync.js';

// In your weight change handler
function handleWeightChange(newWeight, newUnit, newSpecies) {
  // Your existing calculation logic...

  // Update widget (fire-and-forget, won't block UI)
  updateRecoverWidget(newWeight, newUnit, newSpecies);
}
```

---

## 🐛 Troubleshooting

### Issue: "No podspec found for VetdrugsCapacitorPdfshare"

**Cause:** This is an unrelated error with your PDF share plugin, not the widget plugin.

**Fix Options:**

**Option A - Ignore it (if PDF plugin works):**
If your PDF share functionality already works in the app, this error is just a warning and can be ignored.

**Option B - Fix PDF plugin podspec:**
```bash
cd /Users/macsupport/Downloads/VETCALCULATORS-APP/Capacitor_plugins/capacitor-plugin-pdfshare
ls *.podspec  # Check actual filename

# If it's CapacitorPluginPdfshare.podspec, rename it:
mv CapacitorPluginPdfshare.podspec VetdrugsCapacitorPdfshare.podspec

# Also update the name inside the file:
# Change: s.name = 'CapacitorPluginPdfshare'
# To:     s.name = 'VetdrugsCapacitorPdfshare'
```

---

### Issue: Widget Not Appearing in Gallery

**Symptoms:** Can't find widget when adding to Home Screen

**Fixes:**
1. Verify widget extension Bundle ID is correct: `com.vetdrugs.app.RECOVERWidget`
2. Check `@main` is present in `VetDrugsWidget.swift`
3. Clean build: **Product → Clean Build Folder** (Shift+⌘K)
4. Rebuild both App and Widget targets
5. Delete app from iPhone and reinstall

---

### Issue: Widget Shows Blank/Empty

**Symptoms:** Widget displays but shows nothing

**Fixes:**
1. Verify `RECOVERWidgetView.swift` is added to Widget target
2. Check Xcode console for errors (look for red text)
3. Verify App Group is configured for both targets
4. Check file imports are correct (should see `import WidgetKit`, `import SwiftUI`)

---

### Issue: Widget Shows Default Data (Won't Update)

**Symptoms:** Widget always shows 25 kg canine

**Fixes:**
1. Verify App Group identifier matches exactly: `group.com.vetdrugs.app`
2. Check console logs show: "✅ VetDrugsWidget: Saved RECOVER data"
3. Force reload: `VetDrugsWidget.reloadWidgets()`
4. Try calling `updateRECOVERWidget()` manually from console

---

### Issue: Build Errors

**"Undefined symbol: RECOVERData"**
- Fix: Select `RECOVERData.swift` → File Inspector → Check Widget target

**"Undefined symbol: SharedDataManager"**
- Fix: Select `SharedDataManager.swift` → File Inspector → Check Widget target

**"Cannot find 'VetDrugsWidget' in scope"**
- Fix: Run `npx cap sync ios` again, then clean build

---

## ✅ Verification Checklist

Before considering integration complete:

- [ ] Plugin installed: `npm list @vetcalculators/capacitor-widget`
- [ ] Widget extension created in Xcode
- [ ] App Groups configured for both targets (same identifier)
- [ ] All 4 Swift files added to correct targets
- [ ] App builds without errors
- [ ] Widget appears in iOS widget gallery
- [ ] Widget displays default data (25 kg canine, 10 drugs)
- [ ] Widget shows calculated doses correctly
- [ ] Calling `updateRECOVERWidget()` updates the widget
- [ ] All 3 sizes work (small/medium/large)

---

## 📚 Additional Documentation

- **API Reference:** `README.md`
- **Complete Setup:** `INSTALLATION.md`
- **Plugin Overview:** `PLUGIN_SUMMARY.md`
- **RECOVER Compliance:** `RECOVER_GUIDELINES_COMPLIANCE.md`
- **Quick Start:** `QUICK_START.md`

---

## 🎉 Next Steps After Integration

1. Test with different weights (5 kg, 50 kg, 100 kg)
2. Test species toggle (canine vs feline)
3. Test unit conversion (kg vs lbs)
4. Add to TestFlight build for beta testing
5. Get feedback from veterinary professionals

---

## 📞 Support

- **Plugin Issues:** https://github.com/vetcalculators/capacitor-widget/issues
- **VetDrugs App:** Your internal development channel
- **RECOVER Guidelines:** https://recoverinitiative.org/

---

**Integration Time:** ~20-30 minutes (first time)

**Maintenance:** None - widget updates automatically from app

Good luck with the integration! 🚀
