# RECOVER Initiative Guidelines Compliance

This document confirms that the VetDrugs Widget Plugin uses the **official RECOVER Initiative guidelines** for veterinary CPR.

---

## ✅ Official RECOVER Drugs Implemented

All doses match the official RECOVER Initiative CPR guidelines (2012-2024).

### 1. Vasoconstriction

| Drug | Dose | Route | Notes |
|------|------|-------|-------|
| **Epinephrine** | 0.01 mg/kg | IV, IT | Official RECOVER dose |
| **Vasopressin** | 0.8 U/kg | IV, IT | Official RECOVER dose |

### 2. Vagolytic

| Drug | Dose | Route | Notes |
|------|------|-------|-------|
| **Atropine** | 0.04–0.054 mg/kg | IV, IT, IM | Widget uses 0.04 mg/kg (lower end of range) |

### 3. Antiarrhythmic

| Drug | Dose | Route | Notes |
|------|------|-------|-------|
| **Lidocaine** | 2 mg/kg | IV | Over 2–4 minutes |
| **Amiodarone** | 5 mg/kg | IV | Over 2–4 minutes |
| **Esmolol** | 0.5 mg/kg | IV | Over 3–5 minutes, then CRI at 50 µg/kg/min |

### 4. Reversal

| Drug | Dose | Route | Notes |
|------|------|-------|-------|
| **Naloxone** | 0.04 mg/kg | IV, IM, IT | Opioid reversal |
| **Atipamezole** | 100 µg/kg (0.1 mg/kg) | IV, IM | Alpha-2 agonist reversal |
| **Flumazenil** | 0.01 mg/kg | IV | Benzodiazepine reversal |

### 5. Buffer Therapy

| Drug | Dose | Route | Notes |
|------|------|-------|-------|
| **Sodium Bicarbonate** | 1 mEq/kg | IV | Buffer therapy |

---

## 📊 Total Drug Count

**10 drugs** from official RECOVER guidelines are included in the widget.

---

## 🔍 Corrections Made

### Changes from Initial Implementation

1. **Atipamezole dose corrected:**
   - ❌ Initial: 0.05 mg/kg
   - ✅ Corrected: 0.1 mg/kg (100 µg/kg) - per official RECOVER

2. **Esmolol added:**
   - ✅ NEW: 0.5 mg/kg (IV) - antiarrhythmic per RECOVER

3. **Flumazenil added:**
   - ✅ NEW: 0.01 mg/kg (IV) - benzodiazepine reversal per RECOVER

4. **Calcium Chloride removed:**
   - ❌ REMOVED: Not in core RECOVER CPR drug list
   - Note: While calcium may be used in CPR, it's not in the official RECOVER drug table

5. **Drug order reorganized:**
   - Drugs now listed in RECOVER categories:
     - Vasoconstriction first
     - Vagolytic second
     - Antiarrhythmic third
     - Reversal agents fourth
     - Buffer therapy last

---

## 📚 Source

**RECOVER Initiative Official Guidelines**
- Website: https://recoverinitiative.org/
- Guidelines: Reassessment Campaign on Veterinary Resuscitation (RECOVER)
- Years: 2012-2024 updates

---

## ✅ Verification

All doses in `RECOVERData.swift` have been verified against the official RECOVER drug table.

### File Locations

**Drug Data:**
- `ios/Plugin/RECOVERData.swift` - Lines 40-145

**Documentation:**
- `README.md` - Lines 173-193
- `PLUGIN_SUMMARY.md` - Lines 61-81
- `CHANGELOG.md` - Lines 23-42

---

## 🎯 Widget Display Order

The widget displays drugs in this priority order:

1. **Epinephrine** (Vasoconstriction - most critical)
2. **Vasopressin** (Vasoconstriction)
3. **Atropine** (Vagolytic)
4. **Lidocaine** (Antiarrhythmic)
5. **Amiodarone** (Antiarrhythmic)
6. **Esmolol** (Antiarrhythmic)
7. **Naloxone** (Reversal)
8. **Atipamezole** (Reversal)
9. **Flumazenil** (Reversal)
10. **Sodium Bicarbonate** (Buffer)

This order prioritizes life-critical drugs (vasopressors) first, following RECOVER emergency protocols.

---

## 📱 Widget Size Constraints

- **Small Widget (2x2):** Shows top 2 drugs (Epinephrine, Vasopressin)
- **Medium Widget (4x2):** Shows top 4 drugs
- **Large Widget (4x4):** Shows all 10 drugs

---

## ⚖️ Dose Calculation Examples

For a **25 kg canine patient:**

| Drug | Calculation | Displayed Dose |
|------|-------------|----------------|
| Epinephrine | 25 × 0.01 | 0.25 mg |
| Vasopressin | 25 × 0.8 | 20 U |
| Atropine | 25 × 0.04 | 1.0 mg |
| Lidocaine | 25 × 2.0 | 50 mg |
| Amiodarone | 25 × 5.0 | 125 mg |
| Esmolol | 25 × 0.5 | 12.5 mg |
| Naloxone | 25 × 0.04 | 1.0 mg |
| Atipamezole | 25 × 0.1 | 2.5 mg |
| Flumazenil | 25 × 0.01 | 0.25 mg |
| Sodium Bicarb | 25 × 1.0 | 25 mEq |

---

## 🔒 Accuracy Commitment

This widget plugin commits to:

1. **Official Guidelines Only** - Only RECOVER Initiative drugs and doses
2. **No Modifications** - Doses match official guidelines exactly
3. **Regular Updates** - Plugin will be updated if RECOVER guidelines change
4. **Clear Attribution** - RECOVER Initiative credited in all documentation

---

## 📞 RECOVER Initiative Contact

For official RECOVER guidelines updates:
- Website: https://recoverinitiative.org/
- Email: Contact via website

---

## ⚠️ Medical Disclaimer

This widget provides drug dose calculations based on RECOVER guidelines. Always:
- Verify doses before administration
- Follow your institution's protocols
- Use professional veterinary judgment
- RECOVER guidelines are for guidance only

---

**Last Updated:** January 18, 2026
**RECOVER Guidelines Version:** 2012-2024
**Plugin Version:** 1.0.0
