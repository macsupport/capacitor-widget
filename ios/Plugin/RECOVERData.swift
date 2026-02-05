import Foundation

/**
 * RECOVER CPR Protocol Drug Data
 * Based on Reassessment Campaign on Veterinary Resuscitation (RECOVER) guidelines
 * https://recoverinitiative.org/
 */
struct RECOVERDrug: Codable {
    let name: String
    let dosePerKg: Double       // Dose per kg body weight
    let doseUnit: String        // "mg", "mcg", "U" (units)
    let route: String           // Route of administration
    let notes: String?          // Additional notes
    let icon: String           // SF Symbol name
    let order: Int             // Display order

    /// Calculate dose for given weight in kg
    func calculateDose(weightKg: Double) -> String {
        let calculatedDose = dosePerKg * weightKg

        // Format based on magnitude
        if calculatedDose < 1.0 {
            return String(format: "%.2f %@", calculatedDose, doseUnit)
        } else if calculatedDose < 10.0 {
            return String(format: "%.1f %@", calculatedDose, doseUnit)
        } else {
            return String(format: "%.0f %@", calculatedDose, doseUnit)
        }
    }
}

/**
 * RECOVER Protocol Drug Database
 * All drugs used in veterinary CPR according to RECOVER guidelines
 */
class RECOVERData {

    /// Complete list of RECOVER drugs with dosing information
    /// Official RECOVER Initiative Guidelines (2012-2024)
    static let drugs: [RECOVERDrug] = [
        // VASOCONSTRICTION
        RECOVERDrug(
            name: "Epinephrine",
            dosePerKg: 0.01,
            doseUnit: "mg",
            route: "IV, IT",
            notes: "Vasoconstriction",
            icon: "bolt.heart.fill",
            order: 1
        ),

        RECOVERDrug(
            name: "Vasopressin",
            dosePerKg: 0.8,
            doseUnit: "U",
            route: "IV, IT",
            notes: "Vasoconstriction",
            icon: "drop.fill",
            order: 2
        ),

        // VAGOLYTIC
        RECOVERDrug(
            name: "Atropine",
            dosePerKg: 0.04,
            doseUnit: "mg",
            route: "IV, IT, IM",
            notes: "Vagolytic (0.04-0.054 mg/kg)",
            icon: "heart.fill",
            order: 3
        ),

        // ANTIARRHYTHMIC
        RECOVERDrug(
            name: "Lidocaine",
            dosePerKg: 2.0,
            doseUnit: "mg",
            route: "IV",
            notes: "Over 2-4 minutes",
            icon: "waveform.path.ecg",
            order: 4
        ),

        RECOVERDrug(
            name: "Amiodarone",
            dosePerKg: 5.0,
            doseUnit: "mg",
            route: "IV",
            notes: "Over 2-4 minutes",
            icon: "waveform.path.ecg",
            order: 5
        ),

        RECOVERDrug(
            name: "Esmolol",
            dosePerKg: 0.5,
            doseUnit: "mg",
            route: "IV",
            notes: "Over 3-5 min, then CRI at 50 µg/kg/min",
            icon: "waveform.path.ecg",
            order: 6
        ),

        // REVERSAL AGENTS
        RECOVERDrug(
            name: "Naloxone",
            dosePerKg: 0.04,
            doseUnit: "mg",
            route: "IV, IM, IT",
            notes: "Opioid reversal",
            icon: "cross.circle.fill",
            order: 7
        ),

        RECOVERDrug(
            name: "Atipamezole",
            dosePerKg: 0.1,
            doseUnit: "mg",
            route: "IV, IM",
            notes: "Alpha-2 reversal (100 µg/kg)",
            icon: "cross.circle.fill",
            order: 8
        ),

        RECOVERDrug(
            name: "Flumazenil",
            dosePerKg: 0.01,
            doseUnit: "mg",
            route: "IV",
            notes: "Benzodiazepine reversal",
            icon: "cross.circle.fill",
            order: 9
        ),

        // BUFFER THERAPY
        RECOVERDrug(
            name: "Sodium Bicarbonate",
            dosePerKg: 1.0,
            doseUnit: "mEq",
            route: "IV",
            notes: "Buffer therapy",
            icon: "triangle.fill",
            order: 10
        )
    ]

    /// Get drugs sorted by display order
    static func getSortedDrugs() -> [RECOVERDrug] {
        return drugs.sorted { $0.order < $1.order }
    }

    /// Calculate doses for all drugs at given weight
    static func calculateAllDoses(weightKg: Double) -> [[String: Any]] {
        return getSortedDrugs().map { drug in
            [
                "name": drug.name,
                "dose": drug.calculateDose(weightKg: weightKg),
                "route": drug.route,
                "dosePerKg": drug.dosePerKg,
                "doseUnit": drug.doseUnit,
                "notes": drug.notes ?? "",
                "icon": drug.icon
            ]
        }
    }

    /// Convert weight from lbs to kg if needed
    static func convertToKg(weight: Double, unit: String) -> Double {
        if unit.lowercased() == "lbs" {
            return weight * 0.453592
        }
        return weight
    }

    /// Get species-specific adjustments (feline vs canine)
    /// Note: Most RECOVER drugs use same doses, but some may differ
    static func getSpeciesAdjustment(drugName: String, species: String) -> Double {
        // Currently all drugs use same doses for both species
        // This can be expanded if species-specific dosing is needed
        return 1.0
    }
}
