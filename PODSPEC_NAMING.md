# CocoaPods Podspec Naming Convention

## ✅ Fixed: Podspec Naming

The podspec has been correctly named to match Capacitor's naming convention.

---

## Correct Naming

**Podspec File:** `VetcalculatorsCapacitorWidget.podspec`

**Pod Name (inside file):** `VetcalculatorsCapacitorWidget`

---

## Naming Pattern Explanation

Capacitor uses this pattern for podspec names:
- Organization/Scope name in CamelCase (no @ symbol)
- "Capacitor" as middle word
- Plugin name in CamelCase

### Examples from Your App:

| NPM Package | Podspec Name |
|------------|--------------|
| `@capacitor/ios` | `Capacitor` |
| `@capacitor-community/media` | `CapacitorCommunityMedia` |
| `@capacitor-firebase/analytics` | `CapacitorFirebaseAnalytics` |
| `@vetdrugs/capacitor-live-activities` | `VetdrugsCapacitorLiveActivities` |
| `@vetcalculators/capacitor-widget` | `VetcalculatorsCapacitorWidget` |

---

## Why "Vetcalculators" not "Vetdrugs"?

The NPM package is scoped to `@vetcalculators/capacitor-widget`, so the pod name follows that scope:
- **NPM scope:** `@vetcalculators`
- **Pod prefix:** `Vetcalculators`
- **Full pod name:** `VetcalculatorsCapacitorWidget`

This keeps the naming consistent across NPM and CocoaPods.

---

## Verification

After installation in VetDrugs app, your `Podfile.lock` should show:

```ruby
PODS:
  - VetcalculatorsCapacitorWidget (1.0.0):
    - Capacitor
```

And in `Podfile`:
```ruby
pod 'VetcalculatorsCapacitorWidget', :path => '../../node_modules/@vetcalculators/capacitor-widget'
```

---

## If You See Errors

If you see:
```
No podspec found for `VetcalculatorsCapacitorWidget`
```

**Fix:**
1. Verify file exists: `ls capacitor-widget/*.podspec`
2. Check name inside: `grep "s.name" capacitor-widget/*.podspec`
3. Run: `cd VETDrugs && npx cap sync ios`

---

## Related Files Updated

- ✅ `VetcalculatorsCapacitorWidget.podspec` - Renamed and updated
- ✅ `package.json` - Updated files list

---

**Last Updated:** January 18, 2026
