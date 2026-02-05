# Quick Start - VetDrugs Widget Plugin

**5-minute integration guide for experienced developers**

## Install

```bash
cd /path/to/VETDrugs
npm install file:../Capacitor_plugins/capacitor-widget
npx cap sync ios
npx cap open ios
```

## Xcode Setup

### 1. Create Widget Extension
**File → New → Target → Widget Extension**
- Name: `VetDrugsRECOVERWidget`
- Uncheck "Include Configuration Intent"

### 2. Add App Groups (Both Targets)
**Signing & Capabilities → + Capability → App Groups**
- Add: `group.com.vetdrugs.app`
- Check for **App** target
- Check for **VetDrugsRECOVERWidget** target

### 3. Add Files

**To BOTH targets:**
- `ios/Plugin/RECOVERData.swift`
- `ios/Plugin/SharedDataManager.swift`

**To Widget target only:**
- `WidgetExtension/VetDrugsWidget.swift`
- `WidgetExtension/RECOVERWidgetView.swift`

## Usage

```typescript
import { VetDrugsWidget } from '@vetcalculators/capacitor-widget';

// Update widget
await VetDrugsWidget.updateRECOVERWidget({
  weight: 25.5,
  unit: 'kg',
  species: 'canine'
});
```

## Build & Test

1. **Build:** Select App scheme, press ⌘R
2. **Add Widget:** Long-press Home Screen → + → Search "VetDrugs"
3. **Update:** Change weight in app, widget updates within 15 seconds

## That's It!

Full docs: **README.md** | Detailed setup: **INSTALLATION.md**

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Widget not found | Check App Group on both targets |
| Undefined symbol | Add file to widget target |
| Won't update | Call `updateRECOVERWidget()` at least once |

---

**Support:** https://github.com/vetcalculators/capacitor-widget/issues
