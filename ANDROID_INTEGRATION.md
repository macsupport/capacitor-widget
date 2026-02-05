# Android Widget Integration Guide

## Overview
This guide explains how to integrate the RECOVER Android widget into your VetDrugs Capacitor app.

## Prerequisites
- Capacitor 7.x installed
- Android Studio installed
- Minimum Android SDK: API 26 (Android 8.0)
- Target Android SDK: API 34+

## Installation Steps

### 1. Install the Plugin
```bash
cd /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs
npm install @vetcalculators/capacitor-widget
npx cap sync android
```

### 2. Configure Android App

#### Update `android/app/build.gradle`
Add the widget plugin dependency (should auto-sync via Capacitor):
```gradle
dependencies {
    // ... existing dependencies
    implementation project(':@vetcalculators_capacitor-widget')
}
```

#### Update `android/settings.gradle`
Ensure the plugin is included (should auto-sync via Capacitor):
```gradle
include ':@vetcalculators_capacitor-widget'
project(':@vetcalculators_capacitor-widget').projectDir = new File('../node_modules/@vetcalculators/capacitor-widget/android')
```

### 3. Widget Configuration

The widget is automatically registered in the plugin's `AndroidManifest.xml`. No additional configuration needed.

#### Widget Metadata
- **Small Widget**: 2x2 cells (6 drugs displayed)
- **Medium Widget**: 4x2 cells (8 drugs in 3-column layout)
- **Large Widget**: 4x4 cells (10 drugs with full header)
- **Update Frequency**: 30 minutes (can be overridden)
- **Resize Mode**: Horizontal and vertical

### 4. Update Widget Data

Use the same JavaScript API as iOS:

```javascript
import { VetDrugsWidget } from '@vetcalculators/capacitor-widget';

// Update widget with new weight/species
await VetDrugsWidget.updateRECOVERWidget({
  weight: 25.5,
  unit: 'kg',
  species: 'canine'
});
```

The widget will:
1. Calculate RECOVER drug doses based on weight/species
2. Store data in SharedPreferences
3. Trigger widget refresh automatically
4. Display updated doses on Home Screen

### 5. Deep Linking

When user taps the widget, it opens the app with `vetdrugs://recover` intent.

The deep link is already handled in `src/components/app.svelte` (same as iOS):

```javascript
// Capacitor App URL listener
CapApp.addListener('appUrlOpen', (event) => {
  const url = event.url;
  if (url.startsWith('vetdrugs://recover')) {
    // Load RECOVER drugs automatically
    handleRecoverDeepLink();
  }
});
```

### 6. Build and Test

#### Build the App
```bash
cd /Users/macsupport/Downloads/VETCALCULATORS-APP/VETDrugs
npm run build-capacitor-android
npx cap sync android
npx cap open android
```

#### In Android Studio
1. Build and run the app on device/emulator
2. Long-press on Home Screen
3. Select "Widgets"
4. Find "RECOVER CPR" widget
5. Drag widget to Home Screen
6. Choose size (Small, Medium, or Large)

#### Test Widget Functionality
1. **Auto-Update**: Change weight in app → widget should update within 30s
2. **Species Toggle**: Switch dog/cat → widget should show correct species icon
3. **Deep Link**: Tap widget → app should open and load RECOVER drugs
4. **Persistence**: Widget data persists across app restarts

### 7. Troubleshooting

#### Widget Not Updating
- Check Logcat for errors: `adb logcat | grep RECOVERWidget`
- Verify SharedPreferences data:
```bash
adb shell
run-as com.vetdrugs.app
cat shared_prefs/RECOVERWidgetData.xml
```

#### Widget Shows Default Data
- Ensure `updateRECOVERWidget()` is called at least once
- Widget initializes with 25kg canine defaults until first update
- Check network-manager.js is properly initialized

#### Deep Link Not Working
- Verify intent-filter in AndroidManifest.xml
- Check app.svelte has Capacitor App URL listener
- Test deep link from terminal:
```bash
adb shell am start -a android.intent.action.VIEW -d "vetdrugs://recover" com.vetdrugs.app
```

#### Widget Layout Issues
- Small widget: Works best at 2x2 grid cells
- Medium widget: Requires at least 4x2 cells for 3-column layout
- Large widget: Requires 4x4 cells for full display
- Android automatically selects layout based on widget dimensions

## Widget Data Format

### SharedPreferences Storage
```xml
<map>
    <string name="weight">25.0</string>
    <string name="unit">kg</string>
    <string name="species">canine</string>
    <long name="lastUpdated" value="1705680000000" />
    <string name="drugs">[{"name":"Epinephrine","dose":"0.25 mg","route":"IV/IT"}, ...]</string>
</map>
```

### Drug Calculations
The plugin calculates 10 RECOVER drugs automatically:
1. Epinephrine: 0.01 mg/kg IV/IT
2. Atropine: 0.04 mg/kg IV/IT
3. Vasopressin: 0.8 U/kg IV/IT
4. Amiodarone: 5 mg/kg IV
5. Lidocaine: 2 mg/kg IV
6. Magnesium: 30 mg/kg IV (slow)
7. Calcium: 50-150 mg/kg IV (slow)
8. Sodium Bicarb: 1 mEq/kg IV
9. Dextrose: 0.5-1 g/kg IV
10. Naloxone: 0.04 mg/kg IV

## Platform Differences

### iOS vs Android

| Feature | iOS | Android |
|---------|-----|---------|
| UI Framework | SwiftUI | RemoteViews (XML) |
| Data Storage | App Groups | SharedPreferences |
| Update Method | Timeline Provider | BroadcastReceiver |
| Background | Red gradient | Black (red title) |
| Species Icon | SF Symbols | Unicode emoji |
| Update Frequency | As needed | 30 min default |
| Min Version | iOS 16.0 | Android 8.0 |

## Performance Notes

- Widget updates are lightweight (< 1KB data)
- Drug calculations done in native code (Kotlin)
- No network calls required (offline-first)
- Battery impact: Minimal (updates on demand + 30min refresh)
- Memory usage: ~2MB per widget instance

## Security Considerations

- Widget data stored in app-private SharedPreferences
- No sensitive patient data stored in widget
- Only current weight/species displayed
- Deep link scheme `vetdrugs://` is app-specific
- Widget only accessible when app is installed

## Future Enhancements

Potential improvements for future versions:
- [ ] Configurable drug list (let users choose which 10 drugs)
- [ ] Multiple patient support (switch between patients)
- [ ] Dark mode support
- [ ] Interactive widget (Android 12+)
- [ ] Widget configuration activity
- [ ] Export/share widget screenshot

## Support

For issues or questions:
- GitHub Issues: https://github.com/vetcalculators/capacitor-widget/issues
- Check Logcat for Android errors
- Verify Capacitor plugin registration: `npx cap ls`
