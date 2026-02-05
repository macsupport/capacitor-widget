# Quick Start: Testing Android Widget

## Fast Track Setup (5 Minutes)

### Step 1: Build the Plugin
```bash
cd /Users/macsupport/Downloads/VETCALCULATORS-APP/Capacitor_plugins/capacitor-widget
npm run build
```

### Step 2: Install in Main App
```bash
cd /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs

# Install plugin (local path)
npm install ../Capacitor_plugins/capacitor-widget

# Sync with Capacitor
npx cap sync android
```

### Step 3: Open Android Studio
```bash
npx cap open android
```

### Step 4: Build & Run
1. In Android Studio, click **Run** (green play button)
2. Select device/emulator
3. Wait for app to install and launch

### Step 5: Add Widget to Home Screen
1. Long-press on Home Screen
2. Tap **Widgets**
3. Scroll to find **RECOVER CPR**
4. Drag widget to Home Screen
5. Choose size:
   - **Small**: 2x2 grid (6 drugs)
   - **Medium**: 4x2 grid (8 drugs)
   - **Large**: 4x4 grid (10 drugs)

### Step 6: Test Functionality

#### Test 1: Widget Displays Default Data
- ✅ Should show 25.0 kg Canine
- ✅ Red heart ❤️ icon
- ✅ Red "RECOVER CPR" or "CPR" text
- ✅ White drug names and doses
- ✅ Black background

#### Test 2: Weight Change Updates Widget
1. Open VetDrugs app
2. Go to weight input
3. Change weight to **15 kg**
4. Wait 5-10 seconds
5. Check Home Screen widget
6. ✅ Should show **15.0 kg**
7. ✅ Drug doses should recalculate

#### Test 3: Species Toggle Updates Widget
1. Open VetDrugs app
2. Find species radio buttons (dog/cat)
3. Switch to **cat** 🐱
4. Wait 5-10 seconds
5. Check Home Screen widget
6. ✅ Should show cat emoji 🐱
7. ✅ Should say "Feline" (not "Canine")

#### Test 4: Widget Opens RECOVER Drugs
1. Tap anywhere on the widget
2. App should open
3. ✅ Should navigate to home page
4. ✅ Should load "Recover Drug List"
5. ✅ All 10 RECOVER drugs should display
6. ✅ Species should match widget (preserved)

#### Test 5: Multiple Widget Sizes
1. Add all 3 widget sizes to Home Screen
2. Change weight to **30 kg**
3. Wait 10 seconds
4. ✅ All 3 widgets should update
5. Check layouts:
   - Small: 6 drugs, compact header
   - Medium: 8 drugs, 3 columns
   - Large: 10 drugs, full header

## Expected Drug Doses (25kg Canine)

When widget shows **25.0 kg Canine**, verify these doses:

1. **Epinephrine**: 0.25 mg (IV/IT)
2. **Atropine**: 1.00 mg (IV/IT)
3. **Vasopressin**: 20.00 U (IV/IT)
4. **Amiodarone**: 125.00 mg (IV)
5. **Lidocaine**: 50.00 mg (IV)
6. **Magnesium**: 750.00 mg (IV slow)
7. **Calcium**: 1250.00-3750.00 mg (IV slow)
8. **Sodium Bicarb**: 25.00 mEq (IV)
9. **Dextrose**: 12.50-25.00 g (IV)
10. **Naloxone**: 1.00 mg (IV)

## Troubleshooting

### Widget Not Appearing in Picker
```bash
# Check if plugin is registered
npx cap ls | grep capacitor-widget

# Re-sync Capacitor
npx cap sync android --force

# Clean and rebuild
cd android && ./gradlew clean && cd ..
npx cap sync android
```

### Widget Shows Default Data Only
```bash
# Check SharedPreferences
adb shell run-as com.vetdrugs.app
cat shared_prefs/RECOVERWidgetData.xml
exit

# Should show:
# <string name="weight">25.0</string>
# <string name="unit">kg</string>
# <string name="species">canine</string>
```

### Widget Not Updating After Weight Change
1. Check Logcat for errors:
```bash
adb logcat | grep -E "(RECOVERWidget|VetDrugsWidget)"
```

2. Verify widget sync is called in patient.js:
   - Line 88-100: speciesStore.subscribe()
   - Should call updateRecoverWidget() on changes

3. Manually trigger update from app:
   - Open Chrome DevTools
   - Console: `VetDrugsWidget.updateRECOVERWidget({weight: 30, unit: 'kg', species: 'canine'})`

### Deep Link Not Working
```bash
# Test deep link manually
adb shell am start -a android.intent.action.VIEW -d "vetdrugs://recover" com.vetdrugs.app

# Should open app and load RECOVER drugs
```

Check app.svelte lines 989-1044 for URL handler.

### Widget Layout Looks Wrong
- **Small widget too cramped**: Widget might be smaller than 2x2
- **Medium showing 6 drugs**: Widget might be detected as small (< 180dp width)
- **Large showing 8 drugs**: Widget might be detected as medium (< 180dp height)

Try resizing widget on Home Screen.

## Debug Mode

### Enable Verbose Logging

1. Open `VetDrugsWidgetPlugin.kt`
2. Add at top of class:
```kotlin
companion object {
    private const val DEBUG = true
    private fun log(msg: String) {
        if (DEBUG) Log.d("VetDrugsWidget", msg)
    }
}
```

3. Add logging to methods:
```kotlin
@PluginMethod
fun updateRECOVERWidget(call: PluginCall) {
    log("updateRECOVERWidget called with: ${call.data}")
    // ... existing code
}
```

### Watch Logs in Real-Time
```bash
adb logcat -c  # Clear logs
adb logcat | grep -i recover
```

## Performance Check

### Memory Usage
```bash
adb shell dumpsys meminfo com.vetdrugs.app | grep -A 20 "App Summary"
```
Widget should add < 5MB to app memory.

### Battery Impact
```bash
adb shell dumpsys batterystats com.vetdrugs.app
```
Widget updates should be minimal (< 1% battery per day).

## Success Criteria

All tests should pass:
- ✅ Widget displays default data on first add
- ✅ Widget updates when weight changes in app
- ✅ Widget updates when species changes in app
- ✅ Widget tap opens app and loads RECOVER drugs
- ✅ All 3 widget sizes render correctly
- ✅ Drug doses calculate accurately
- ✅ Species icon shows correct animal
- ✅ Deep link preserves user's species selection
- ✅ Widget persists across app restarts
- ✅ Multiple widget instances all update

## Next Steps After Testing

1. **If all tests pass**: Widget is production-ready! 🎉
2. **If issues found**: Check ANDROID_INTEGRATION.md troubleshooting section
3. **Submit to Google Play**: Ensure widget is highlighted in app listing
4. **User documentation**: Add widget instructions to app help section

## Getting Help

- **Check logs**: `adb logcat | grep RECOVER`
- **Verify data**: `adb shell run-as com.vetdrugs.app`
- **Review code**: See ANDROID_IMPLEMENTATION_SUMMARY.md
- **Deep dive**: See ANDROID_INTEGRATION.md

## Estimated Testing Time

- Initial setup: 5 minutes
- Basic functionality: 10 minutes
- All test cases: 20 minutes
- Troubleshooting (if needed): 10-30 minutes

**Total**: 25-65 minutes for complete Android widget validation
