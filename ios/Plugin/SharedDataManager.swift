import Foundation

/**
 * SharedDataManager
 * Manages data shared between the main app and widget extension via App Group
 */
class SharedDataManager {

    /// App Group identifier - must match in both app and widget
    static let appGroupIdentifier = "group.com.vetdrugs.app"

    /// UserDefaults key for RECOVER widget data
    private static let recoverWidgetKey = "recoverWidgetData"

    /// UserDefaults key for Saved Pages widget data
    private static let savedPagesWidgetKey = "savedPagesWidgetData"

    /// Shared UserDefaults instance
    private static var sharedDefaults: UserDefaults? {
        return UserDefaults(suiteName: appGroupIdentifier)
    }

    // MARK: - RECOVER Widget Data

    /**
     * Save RECOVER widget data to shared container
     */
    static func saveRECOVERData(weight: Double, unit: String, species: String) -> Bool {
        guard let defaults = sharedDefaults else {
            print("❌ VetDrugsWidget: Failed to access App Group")
            return false
        }

        // Convert to kg for calculations
        let weightKg = RECOVERData.convertToKg(weight: weight, unit: unit)

        // Calculate doses for all drugs
        let calculatedDrugs = RECOVERData.calculateAllDoses(weightKg: weightKg)

        // Create data dictionary
        let widgetData: [String: Any] = [
            "weight": weight,
            "unit": unit,
            "species": species,
            "weightKg": weightKg,
            "drugs": calculatedDrugs,
            "lastUpdated": Date().timeIntervalSince1970
        ]

        // Save to shared defaults
        defaults.set(widgetData, forKey: recoverWidgetKey)
        defaults.synchronize()

        print("✅ VetDrugsWidget: Saved RECOVER data - \(weight) \(unit) (\(species))")
        print("   Calculated \(calculatedDrugs.count) drug doses")

        return true
    }

    /**
     * Load RECOVER widget data from shared container
     */
    static func loadRECOVERData() -> [String: Any]? {
        guard let defaults = sharedDefaults else {
            print("❌ VetDrugsWidget: Failed to access App Group")
            return nil
        }

        guard let data = defaults.dictionary(forKey: recoverWidgetKey) else {
            print("⚠️ VetDrugsWidget: No RECOVER data found")
            return nil
        }

        print("✅ VetDrugsWidget: Loaded RECOVER data")
        return data
    }

    /**
     * Get default RECOVER data (25 kg canine)
     */
    static func getDefaultRECOVERData() -> [String: Any] {
        let defaultWeight = 25.0
        let defaultUnit = "kg"
        let defaultSpecies = "canine"

        let calculatedDrugs = RECOVERData.calculateAllDoses(weightKg: defaultWeight)

        return [
            "weight": defaultWeight,
            "unit": defaultUnit,
            "species": defaultSpecies,
            "weightKg": defaultWeight,
            "drugs": calculatedDrugs,
            "lastUpdated": Date().timeIntervalSince1970
        ]
    }

    /**
     * Check if RECOVER data exists in shared storage
     */
    static func hasRECOVERData() -> Bool {
        guard let defaults = sharedDefaults else { return false }
        return defaults.dictionary(forKey: recoverWidgetKey) != nil
    }

    // MARK: - Saved Pages Widget Data

    /**
     * Save Saved Pages widget data to shared container
     * @param pages - Array of page dictionaries with id, name, and url
     */
    static func saveSavedPagesData(pages: [[String: String]]) -> Bool {
        // Convert to Any type and call the main function
        let pagesWithAny: [[String: Any]] = pages.map { dict in
            var newDict: [String: Any] = [:]
            for (key, value) in dict {
                newDict[key] = value
            }
            return newDict
        }
        return saveSavedPagesDataWithCount(pages: pagesWithAny)
    }

    /**
     * Save Saved Pages widget data with drug count to shared container
     * @param pages - Array of page dictionaries with id, name, url, and drugCount
     */
    static func saveSavedPagesDataWithCount(pages: [[String: Any]]) -> Bool {
        print("💾 [PLUGIN] saveSavedPagesDataWithCount: Starting save...")
        print("💾 [PLUGIN] App Group ID: \(appGroupIdentifier)")
        print("💾 [PLUGIN] Pages to save: \(pages.count)")

        guard let defaults = sharedDefaults else {
            print("❌ [PLUGIN] Failed to access App Group for Saved Pages - sharedDefaults is nil!")
            print("❌ [PLUGIN] UserDefaults(suiteName: \"\(appGroupIdentifier)\") returned nil")
            print("❌ [PLUGIN] Check that App Group is properly configured in Xcode signing")
            return false
        }

        print("💾 [PLUGIN] Got sharedDefaults successfully")

        // Create data dictionary
        let widgetData: [String: Any] = [
            "pages": pages,
            "pageCount": pages.count,
            "lastUpdated": Date().timeIntervalSince1970
        ]

        print("💾 [PLUGIN] Widget data created: \(widgetData)")

        // Save to shared defaults
        defaults.set(widgetData, forKey: savedPagesWidgetKey)
        let syncResult = defaults.synchronize()

        print("💾 [PLUGIN] Saved to UserDefaults with key: \(savedPagesWidgetKey)")
        print("💾 [PLUGIN] synchronize() returned: \(syncResult)")

        // Verify the save
        if let verifyData = defaults.dictionary(forKey: savedPagesWidgetKey) {
            print("✅ [PLUGIN] Verification: Data saved successfully!")
            print("✅ [PLUGIN] Verification: Keys in saved data: \(verifyData.keys)")
            if let savedPages = verifyData["pages"] as? [[String: Any]] {
                print("✅ [PLUGIN] Verification: \(savedPages.count) pages in saved data")
            }
        } else {
            print("❌ [PLUGIN] Verification FAILED: Could not read back saved data!")
        }

        print("✅ [PLUGIN] saveSavedPagesDataWithCount completed - saved \(pages.count) pages")
        return true
    }

    /**
     * Load Saved Pages widget data from shared container
     */
    static func loadSavedPagesData() -> [[String: Any]]? {
        print("📖 [PLUGIN] loadSavedPagesData: Starting load...")
        print("📖 [PLUGIN] App Group ID: \(appGroupIdentifier)")

        guard let defaults = sharedDefaults else {
            print("❌ [PLUGIN] Failed to access App Group for Saved Pages - sharedDefaults is nil!")
            return nil
        }

        print("📖 [PLUGIN] Got sharedDefaults successfully")

        guard let data = defaults.dictionary(forKey: savedPagesWidgetKey) else {
            print("⚠️ [PLUGIN] No data found for key '\(savedPagesWidgetKey)'")
            // List all keys for debugging
            let allKeys = defaults.dictionaryRepresentation().keys
            print("📖 [PLUGIN] Available keys in UserDefaults: \(Array(allKeys).prefix(10).joined(separator: ", "))...")
            return nil
        }

        print("📖 [PLUGIN] Found data dictionary with keys: \(data.keys)")

        guard let pages = data["pages"] as? [[String: Any]] else {
            print("⚠️ [PLUGIN] 'pages' key not found or wrong type")
            print("📖 [PLUGIN] data['pages'] raw value: \(String(describing: data["pages"]))")
            print("📖 [PLUGIN] data['pages'] type: \(type(of: data["pages"]))")
            return nil
        }

        print("✅ [PLUGIN] Loaded \(pages.count) saved pages")
        for (index, page) in pages.enumerated() {
            print("📖 [PLUGIN]   Page \(index): \(page)")
        }
        return pages
    }

    /**
     * Check if Saved Pages data exists in shared storage
     */
    static func hasSavedPagesData() -> Bool {
        guard let defaults = sharedDefaults else { return false }
        return defaults.dictionary(forKey: savedPagesWidgetKey) != nil
    }

    // MARK: - Utility Methods

    /**
     * Clear all widget data (for testing/debugging)
     */
    static func clearAllData() {
        guard let defaults = sharedDefaults else { return }
        defaults.removeObject(forKey: recoverWidgetKey)
        defaults.removeObject(forKey: savedPagesWidgetKey)
        defaults.synchronize()
        print("🗑️ VetDrugsWidget: Cleared all data")
    }

    /**
     * Get formatted timestamp for display
     */
    static func getFormattedTimestamp(_ timestamp: TimeInterval) -> String {
        let date = Date(timeIntervalSince1970: timestamp)
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
