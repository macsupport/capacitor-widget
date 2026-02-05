# Installation Guide - VetDrugs Widget Plugin

Quick start guide for integrating the RECOVER Emergency Widget into VetDrugs.

## Prerequisites

- Xcode 15+
- VetDrugs app with Capacitor 7
- iOS device/simulator running iOS 14+

## Step 1: Install Plugin (5 minutes)

```bash
cd /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs

# Install plugin
npm install file:../Capacitor_plugins/capacitor-widget

# Sync to iOS
npx cap sync ios
```

## Step 2: Xcode Widget Extension Setup (10 minutes)

### Create Widget Extension

1. Open Xcode:
   ```bash
   npx cap open ios
   ```

2. **File → New → Target**

3. Select **Widget Extension**
   - Product Name: `VetDrugsRECOVERWidget`
   - Team: Your development team
   - Language: Swift
   - Uncheck "Include Configuration Intent"
   - Click Finish

4. When prompted "Activate scheme?", click **Activate**

### Configure App Groups

**For App Target:**
1. Select **App** target in project navigator
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability**
4. Add **App Groups**
5. Click **+** button
6. Enter: `group.com.vetdrugs.app`
7. Check the box next to it

**For Widget Target:**
1. Select **VetDrugsRECOVERWidget** target
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability**
4. Add **App Groups**
5. Click **+** button (or select existing)
6. Enter: `group.com.vetdrugs.app`
7. Check the box next to it

### Add Plugin Files to Xcode

**Add to BOTH App and Widget targets:**

1. In Xcode, right-click **App** group
2. Select **Add Files to "App"...**
3. Navigate to:
   ```
   /Users/macsupport/Downloads/VETCALCULATORS-APP/
   Capacitor_plugins/capacitor-widget/ios/Plugin/
   ```
4. Select these files:
   - ✅ `RECOVERData.swift`
   - ✅ `SharedDataManager.swift`
5. **IMPORTANT:** Check **both** targets:
   - ✅ App
   - ✅ VetDrugsRECOVERWidget
6. Click **Add**

**Add to Widget target only:**

1. Right-click **VetDrugsRECOVERWidget** group
2. Select **Add Files to "App"...**
3. Navigate to:
   ```
   /Users/macsupport/Downloads/VETCALCULATORS-APP/
   Capacitor_plugins/capacitor-widget/WidgetExtension/
   ```
4. Select these files:
   - ✅ `VetDrugsWidget.swift`
   - ✅ `RECOVERWidgetView.swift`
5. Check **only** VetDrugsRECOVERWidget target
6. Click **Add**

### Update Widget Entry Point

1. Find the auto-generated widget file (usually named `VetDrugsRECOVERWidget.swift` in the widget group)
2. **Delete** the default `ContentView.swift` if Xcode created it
3. The `VetDrugsWidget.swift` file you added should contain the `@main` entry point

### Verify File Targets

Click each file and check **Target Membership** in right panel:

| File | App Target | Widget Target |
|------|-----------|---------------|
| `RECOVERData.swift` | ✅ | ✅ |
| `SharedDataManager.swift` | ✅ | ✅ |
| `VetDrugsWidget.swift` | ❌ | ✅ |
| `RECOVERWidgetView.swift` | ❌ | ✅ |

## Step 3: Build & Test (5 minutes)

### Build the App

1. Select **App** scheme in Xcode
2. Select your iPhone (not simulator for testing widgets)
3. Press **⌘R** or click Run

### Add Widget to Home Screen

1. Long-press on Home Screen
2. Tap **+** in top-left corner
3. Search for "VetDrugs"
4. Select **RECOVER CPR** widget
5. Choose size (Small/Medium/Large)
6. Tap **Add Widget**
7. Tap **Done**

### Test Widget Updates

In your app:

```typescript
import { VetDrugsWidget } from '@vetcalculators/capacitor-widget';

// Test update
await VetDrugsWidget.updateRECOVERWidget({
  weight: 30.0,
  unit: 'kg',
  species: 'canine'
});
```

Widget should update within 15 seconds on Home Screen.

## Step 4: Integrate in VetDrugs App (Optional)

### Create Widget Sync Module

```bash
touch /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs/src/js/widget/widget-sync.js
```

```javascript
// src/js/widget/widget-sync.js
import { VetDrugsWidget } from '@vetcalculators/capacitor-widget';
import { Capacitor } from '@capacitor/core';

export async function updateRecoverWidget(weight, unit = 'kg', species = 'canine') {
  if (!Capacitor.isNativePlatform()) {
    return; // Web doesn't support widgets
  }

  try {
    await VetDrugsWidget.updateRECOVERWidget({
      weight: weight,
      unit: unit,
      species: species
    });
    console.log('✅ RECOVER widget updated');
  } catch (error) {
    console.log('⚠️ Widget update failed (user may not have added widget):', error);
  }
}
```

### Call from Weight Input

In your weight input handler (e.g., `home.svelte`):

```javascript
import { updateRecoverWidget } from '../js/widget/widget-sync.js';

function handleWeightChange(newWeight, newUnit, newSpecies) {
  // Your existing calculation logic...

  // Update widget (fire-and-forget)
  updateRecoverWidget(newWeight, newUnit, newSpecies);
}
```

## Troubleshooting

### "App Group Not Found"

**Symptoms:** Widget shows default 25 kg data, doesn't update

**Fix:**
1. Check App Group is added to **both** targets
2. Verify identifier is exactly: `group.com.vetdrugs.app`
3. Clean build: **Product → Clean Build Folder**
4. Rebuild app

### "Undefined symbol: RECOVERData"

**Symptoms:** Build fails with linker error

**Fix:**
1. Select `RECOVERData.swift` in Xcode
2. Open **File Inspector** (right panel)
3. Check **Target Membership** for Widget target
4. Rebuild

### Widget Not Appearing in Gallery

**Symptoms:** Can't find widget when adding to Home Screen

**Fix:**
1. Verify widget extension has correct Bundle ID
2. Check `@main` is present in `VetDrugsWidget.swift`
3. Clean and rebuild widget target
4. Restart iPhone

### Widget Shows Empty/Blank

**Symptoms:** Widget displays but is blank

**Fix:**
1. Check `RECOVERWidgetView.swift` is added to widget target
2. Verify SwiftUI imports are correct
3. Check Xcode console for widget errors

## Verification Checklist

Before deploying:

- [ ] Plugin installed: `npm list @vetcalculators/capacitor-widget`
- [ ] App Groups configured for both targets
- [ ] Files added to correct targets (see table above)
- [ ] Widget builds without errors
- [ ] Widget appears in gallery
- [ ] Widget displays default data (25 kg)
- [ ] Widget updates when calling `updateRECOVERWidget()`
- [ ] All 3 sizes work (small/medium/large)

## Next Steps

Once working:
1. Test with different weights (5 kg, 50 kg)
2. Test species toggle (canine/feline)
3. Test unit conversion (kg/lbs)
4. Add to TestFlight build
5. Get feedback from beta testers

## Support

Issues with installation?
- Check Xcode console for error logs
- Verify App Group identifier matches
- Ensure all files are added to correct targets
- Try clean build and reinstall app

For bugs: https://github.com/vetcalculators/capacitor-widget/issues
