# @vetcalculators/capacitor-widget

iOS Home Screen widgets for Capacitor apps - RECOVER emergency widget for veterinary drug calculations.

## Features

- 🚨 **RECOVER CPR Widget** - Emergency drug doses always accessible on Home Screen
- 📱 **Multiple Sizes** - Small, Medium, and Large widget layouts
- 🔄 **Auto-Update** - Widget updates when app calculates doses
- 🐕 **Species Support** - Canine and Feline dosing
- ⚖️ **Weight Configuration** - kg or lbs unit support
- 💉 **9 CPR Drugs** - Complete RECOVER protocol included

## Requirements

- iOS 14.0+
- Capacitor 7.0+
- Xcode 15+

## Installation

### 1. Install Plugin

```bash
cd /path/to/your/capacitor/app
npm install @vetcalculators/capacitor-widget
npx cap sync ios
```

### 2. Xcode Setup

#### A. Add Widget Extension

1. Open your project in Xcode: `npx cap open ios`
2. File → New → Target
3. Select **Widget Extension**
4. Name: `VetDrugsRECOVERWidget`
5. Bundle ID: `com.yourapp.id.RECOVERWidget`
6. Uncheck "Include Configuration Intent"

#### B. Add App Group

1. Select **App** target → Signing & Capabilities
2. Click **+ Capability** → App Groups
3. Click **+** and add: `group.com.vetdrugs.app`
4. Select **VetDrugsRECOVERWidget** target
5. Repeat: Add same App Group capability

#### C. Copy Widget Files

Copy these files from the plugin to your Widget Extension:

```
WidgetExtension/
├── VetDrugsWidget.swift
├── RECOVERWidgetView.swift
```

Also copy these shared files to **BOTH** App target and Widget target:

```
ios/Plugin/
├── RECOVERData.swift
├── SharedDataManager.swift
```

**In Xcode:**
1. Drag files into your project
2. Check **both** App and Widget targets when adding

#### D. Update Widget Entry Point

Open your widget's main file (created by Xcode) and replace contents with:

```swift
import WidgetKit
import SwiftUI

@main
struct VetDrugsRECOVERWidget: Widget {
    let kind: String = "VetDrugsRECOVERWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RECOVERProvider()) { entry in
            RECOVERWidgetView(entry: entry)
        }
        .configurationDisplayName("RECOVER CPR")
        .description("Emergency CPR drug doses")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
```

## Usage

### Check Support

```typescript
import { VetDrugsWidget } from '@vetcalculators/capacitor-widget';

const { supported } = await VetDrugsWidget.isSupported();
if (supported) {
  console.log('Widgets available!');
}
```

### Update Widget

```typescript
// Update RECOVER widget with patient weight
await VetDrugsWidget.updateRECOVERWidget({
  weight: 25.5,
  unit: 'kg',
  species: 'canine'
});

// Widget automatically refreshes on Home Screen
```

### Get Current Data

```typescript
// Get current widget data (debugging)
const data = await VetDrugsWidget.getWidgetData();
console.log(`Weight: ${data.weight} ${data.unit}`);
console.log(`Drugs: ${data.drugs.length}`);
```

### Force Reload

```typescript
// Force widget to refresh immediately
await VetDrugsWidget.reloadWidgets();
```

## Integration Example

### Svelte App Integration

```typescript
// src/js/widget/widget-sync.js
import { VetDrugsWidget } from '@vetcalculators/capacitor-widget';
import { Capacitor } from '@capacitor/core';

export async function updateRecoverWidget(weight, species = 'canine') {
  if (!Capacitor.isNativePlatform()) return;

  try {
    await VetDrugsWidget.updateRECOVERWidget({
      weight: weight,
      unit: 'kg',
      species: species
    });
    console.log('✅ Widget updated');
  } catch (error) {
    console.log('Widget update failed:', error);
  }
}
```

```javascript
// src/pages/home.svelte
import { updateRecoverWidget } from '../js/widget/widget-sync.js';

function onWeightChange(newWeight, newSpecies) {
  // Your calculation logic...

  // Update widget
  updateRecoverWidget(newWeight, newSpecies);
}
```

## RECOVER Drug Protocol

The widget includes these CPR drugs based on official RECOVER Initiative guidelines:

| Drug | Dose | Route | Indication |
|------|------|-------|------------|
| **Vasoconstriction** |
| Epinephrine | 0.01 mg/kg | IV, IT | Vasoconstriction |
| Vasopressin | 0.8 U/kg | IV, IT | Vasoconstriction |
| **Vagolytic** |
| Atropine | 0.04–0.054 mg/kg | IV, IT, IM | Vagolytic |
| **Antiarrhythmic** |
| Lidocaine | 2 mg/kg | IV | Over 2-4 minutes |
| Amiodarone | 5 mg/kg | IV | Over 2-4 minutes |
| Esmolol | 0.5 mg/kg | IV | Over 3-5 min, then CRI |
| **Reversal** |
| Naloxone | 0.04 mg/kg | IV, IM, IT | Opioid reversal |
| Atipamezole | 100 µg/kg | IV, IM | Alpha-2 reversal |
| Flumazenil | 0.01 mg/kg | IV | Benzodiazepine reversal |
| **Buffer Therapy** |
| Sodium Bicarb | 1 mEq/kg | IV | Buffer therapy |

## Widget Sizes

### Small (2x2 grid)
- Header with species and weight
- Top 2 drugs

### Medium (4x2 grid)
- Header with weight/species
- Top 4 drugs with routes

### Large (4x4 grid)
- Full header
- Up to 9 drugs with complete info
- Tap-to-open footer

## API Reference

### `isSupported()`

Check if widgets are supported.

**Returns:** `Promise<{ supported: boolean }>`

---

### `updateRECOVERWidget(options)`

Update RECOVER widget data.

**Parameters:**
- `weight` (number) - Patient weight
- `unit` (string) - "kg" or "lbs" (default: "kg")
- `species` (string) - "canine" or "feline" (default: "canine")

**Returns:** `Promise<{ success: boolean }>`

---

### `reloadWidgets()`

Force reload all widget timelines.

**Returns:** `Promise<{ success: boolean }>`

---

### `getWidgetData()`

Get current widget data from storage.

**Returns:** `Promise<RECOVERWidgetData>`

```typescript
interface RECOVERWidgetData {
  weight: number;
  unit: 'kg' | 'lbs';
  species: 'canine' | 'feline';
  drugs: CalculatedDrug[];
  lastUpdated: number;
}
```

## Troubleshooting

### Widget Not Appearing

1. Verify App Group is added to **both** App and Widget targets
2. Check Bundle IDs are correct
3. Rebuild: `npm run build-cap && npx cap sync ios`
4. Delete app from device and reinstall

### Widget Shows Default Data

1. Call `updateRECOVERWidget()` from your app at least once
2. Check Xcode console for "✅ VetDrugsWidget: Saved RECOVER data"
3. Verify App Group identifier matches: `group.com.vetdrugs.app`

### Build Errors

```
Undefined symbol: RECOVERData
```
**Fix:** Add `RECOVERData.swift` to Widget target

```
Undefined symbol: SharedDataManager
```
**Fix:** Add `SharedDataManager.swift` to Widget target

### Widget Not Updating

1. Verify you're calling `updateRECOVERWidget()` after weight changes
2. Check that widget is actually added to Home Screen
3. Force reload: `await VetDrugsWidget.reloadWidgets()`

## Advanced Configuration

### Custom App Group

If you need to use a different App Group identifier:

1. **Update SharedDataManager.swift:**
   ```swift
   static let appGroupIdentifier = "group.your.custom.id"
   ```

2. **Update in Xcode:**
   - App target → App Groups → Change identifier
   - Widget target → App Groups → Change identifier

3. **Update Info.plist for both targets**

## Development

### Build Plugin

```bash
npm install
npm run build
```

### Test Changes

```bash
# In your Capacitor app
npm install file:../path/to/capacitor-widget
npx cap sync ios
```

## Publishing

When ready to publish to npm:

```bash
npm run build
npm publish --access public
```

## Credits

- **RECOVER Initiative:** https://recoverinitiative.org/
- **Developed by:** VetCalculators
- **License:** MIT

## Support

- Issues: https://github.com/vetcalculators/capacitor-widget/issues
- VetDrugs App: https://vetdrugs.app

---

⚠️ **Medical Disclaimer:** This widget provides drug dose calculations based on RECOVER guidelines. Always verify doses and follow your institution's protocols. Not a substitute for professional veterinary judgment.
