# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-01-18

### Added
- 🎉 Initial release of VetDrugs Widget Plugin
- 🚨 RECOVER Emergency CPR widget with 10 drugs (official RECOVER guidelines)
- 📱 Support for Small, Medium, and Large widget sizes
- 🐕 Canine and Feline species support
- ⚖️ Weight configuration in kg or lbs
- 🔄 Auto-update via App Group shared storage
- 💉 Complete RECOVER Initiative protocol drug data
- 📚 Comprehensive documentation and installation guide

### Features
- `isSupported()` - Check widget availability
- `updateRECOVERWidget()` - Update widget data
- `reloadWidgets()` - Force refresh timelines
- `getWidgetData()` - Retrieve current configuration

### Drugs Included (Official RECOVER Initiative Guidelines)
**Vasoconstriction:**
1. Epinephrine (0.01 mg/kg)
2. Vasopressin (0.8 U/kg)

**Vagolytic:**
3. Atropine (0.04–0.054 mg/kg)

**Antiarrhythmic:**
4. Lidocaine (2 mg/kg)
5. Amiodarone (5 mg/kg)
6. Esmolol (0.5 mg/kg)

**Reversal:**
7. Naloxone (0.04 mg/kg)
8. Atipamezole (100 µg/kg = 0.1 mg/kg)
9. Flumazenil (0.01 mg/kg)

**Buffer Therapy:**
10. Sodium Bicarbonate (1 mEq/kg)

### Requirements
- iOS 14.0+
- Capacitor 7.0+
- Xcode 15+

### Known Issues
- None

---

## Roadmap

### [1.1.0] - Future
- [ ] Configurable widget (user picks weight via widget settings)
- [ ] Deep linking to app on widget tap
- [ ] Dark mode theme support
- [ ] Accessibility improvements
- [ ] Localization support

### [2.0.0] - Future
- [ ] Last Calculation widget (auto-updates from app)
- [ ] Preset Selection widget
- [ ] Favorite Drugs quick reference
- [ ] iOS 17 interactive buttons
- [ ] StandBy mode optimization

---

## Support

- Documentation: [README.md](./README.md)
- Installation: [INSTALLATION.md](./INSTALLATION.md)
- Issues: https://github.com/vetcalculators/capacitor-widget/issues
