import Foundation
import Capacitor
import WidgetKit

/**
 * VetDrugs Widget Plugin
 * Provides iOS Home Screen widgets for RECOVER emergency drug calculations
 */
@objc(VetDrugsWidgetPlugin)
public class VetDrugsWidgetPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "VetDrugsWidgetPlugin"
    public let jsName = "VetDrugsWidget"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "isSupported", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "updateRECOVERWidget", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "updateSavedPagesWidget", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "reloadWidgets", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getWidgetData", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getSavedPagesData", returnType: CAPPluginReturnPromise)
    ]

    // MARK: - Plugin Lifecycle

    public override func load() {
        print("📱 VetDrugsWidget: Plugin loaded")
    }

    // MARK: - isSupported

    /**
     * Check if widgets are supported on this device
     * Widgets require iOS 14+
     */
    @objc func isSupported(_ call: CAPPluginCall) {
        if #available(iOS 14.0, *) {
            call.resolve([
                "supported": true
            ])
        } else {
            call.resolve([
                "supported": false
            ])
        }
    }

    // MARK: - updateRECOVERWidget

    /**
     * Update RECOVER widget with new weight/species
     * Saves data to App Group and reloads widget timelines
     */
    @objc func updateRECOVERWidget(_ call: CAPPluginCall) {
        guard #available(iOS 14.0, *) else {
            call.resolve([
                "success": false,
                "error": "Widgets require iOS 14 or later"
            ])
            return
        }

        // Get parameters
        guard let weight = call.getDouble("weight") else {
            call.reject("Weight is required")
            return
        }

        let unit = call.getString("unit") ?? "kg"
        let species = call.getString("species") ?? "canine"

        // Validate parameters
        if weight <= 0 {
            call.reject("Weight must be greater than 0")
            return
        }

        if unit != "kg" && unit != "lbs" {
            call.reject("Unit must be 'kg' or 'lbs'")
            return
        }

        if species != "canine" && species != "feline" {
            call.reject("Species must be 'canine' or 'feline'")
            return
        }

        // Save data to shared container
        let success = SharedDataManager.saveRECOVERData(
            weight: weight,
            unit: unit,
            species: species
        )

        if !success {
            call.reject("Failed to save widget data")
            return
        }

        // Reload widget timelines
        WidgetCenter.shared.reloadAllTimelines()
        print("🔄 VetDrugsWidget: Reloaded all widget timelines")

        call.resolve([
            "success": true
        ])
    }

    // MARK: - updateSavedPagesWidget

    /**
     * Update Saved Pages widget with user's selected pages
     * Saves data to App Group and reloads widget timelines
     */
    @objc func updateSavedPagesWidget(_ call: CAPPluginCall) {
        print("📄 ════════════════════════════════════════════════════")
        print("📄 updateSavedPagesWidget CALLED")

        guard #available(iOS 14.0, *) else {
            print("📄 ERROR: iOS version too old")
            call.resolve([
                "success": false,
                "error": "Widgets require iOS 14 or later"
            ])
            return
        }

        // Get pages array from call
        guard let pagesArray = call.getArray("pages") as? [[String: Any]] else {
            print("📄 ERROR: Pages array is missing or invalid")
            call.reject("Pages array is required")
            return
        }

        print("📄 Received \(pagesArray.count) pages from JavaScript")

        // Convert to the format expected by SharedDataManager
        var pages: [[String: Any]] = []
        for (index, page) in pagesArray.enumerated() {
            let name = page["name"] as? String ?? "Page \(index + 1)"
            let id = page["id"] as? String ?? UUID().uuidString
            let drugCount = page["drugCount"] as? Int ?? 0

            // Create URL-encoded deep link
            let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? name
            let url = page["url"] as? String ?? "vetdrugs://savedpage/\(encodedName)"

            print("📄   Page \(index + 1): name='\(name)', id='\(id)', drugCount=\(drugCount), url='\(url)'")

            pages.append([
                "id": id,
                "name": name,
                "url": url,
                "drugCount": drugCount
            ])
        }

        // Save data to shared container
        print("📄 Calling SharedDataManager.saveSavedPagesData with \(pages.count) pages...")
        print("📄 App Group ID: \(SharedDataManager.appGroupIdentifier)")

        let success = SharedDataManager.saveSavedPagesDataWithCount(pages: pages)
        print("📄 Save result: \(success ? "SUCCESS" : "FAILED")")

        if !success {
            print("📄 ERROR: Failed to save to App Group shared container")
            call.reject("Failed to save saved pages widget data")
            return
        }

        // Verify the save by reading back
        if let savedPages = SharedDataManager.loadSavedPagesData() {
            print("📄 Verification: Read back \(savedPages.count) pages from storage")
        } else {
            print("📄 WARNING: Could not read back saved pages!")
        }

        // Reload widget timelines
        WidgetCenter.shared.reloadAllTimelines()
        print("🔄 VetDrugsWidget: Reloaded all widget timelines for Saved Pages")
        print("📄 ════════════════════════════════════════════════════")

        call.resolve([
            "success": true,
            "pageCount": pages.count
        ])
    }

    // MARK: - reloadWidgets

    /**
     * Force reload all widget timelines
     * Call this to refresh widgets immediately
     */
    @objc func reloadWidgets(_ call: CAPPluginCall) {
        guard #available(iOS 14.0, *) else {
            call.resolve([
                "success": false,
                "error": "Widgets require iOS 14 or later"
            ])
            return
        }

        WidgetCenter.shared.reloadAllTimelines()
        print("🔄 VetDrugsWidget: Manually reloaded all widget timelines")

        call.resolve([
            "success": true
        ])
    }

    // MARK: - getWidgetData

    /**
     * Get current widget data from shared storage
     * Useful for debugging or syncing UI with widget state
     */
    @objc func getWidgetData(_ call: CAPPluginCall) {
        guard #available(iOS 14.0, *) else {
            call.resolve([
                "weight": 0,
                "unit": "kg",
                "species": "canine",
                "drugs": [],
                "lastUpdated": 0
            ])
            return
        }

        // Try to load existing data
        if let data = SharedDataManager.loadRECOVERData() {
            var result: [String: Any] = [:]

            result["weight"] = data["weight"] ?? 0
            result["unit"] = data["unit"] ?? "kg"
            result["species"] = data["species"] ?? "canine"
            result["drugs"] = data["drugs"] ?? []
            result["lastUpdated"] = (data["lastUpdated"] as? TimeInterval ?? 0) * 1000 // Convert to ms

            call.resolve(result)
        } else {
            // Return default data
            let defaultData = SharedDataManager.getDefaultRECOVERData()

            var result: [String: Any] = [:]
            result["weight"] = defaultData["weight"] ?? 25.0
            result["unit"] = defaultData["unit"] ?? "kg"
            result["species"] = defaultData["species"] ?? "canine"
            result["drugs"] = defaultData["drugs"] ?? []
            result["lastUpdated"] = (defaultData["lastUpdated"] as? TimeInterval ?? 0) * 1000

            call.resolve(result)
        }
    }

    // MARK: - getSavedPagesData

    /**
     * Get current saved pages widget data from shared storage
     * Useful for debugging or syncing UI with widget state
     */
    @objc func getSavedPagesData(_ call: CAPPluginCall) {
        guard #available(iOS 14.0, *) else {
            call.resolve([
                "pages": [],
                "pageCount": 0,
                "lastUpdated": 0
            ])
            return
        }

        // Try to load existing data
        if let pages = SharedDataManager.loadSavedPagesData() {
            call.resolve([
                "pages": pages,
                "pageCount": pages.count,
                "lastUpdated": Date().timeIntervalSince1970 * 1000
            ])
        } else {
            // Return empty data
            call.resolve([
                "pages": [],
                "pageCount": 0,
                "lastUpdated": 0
            ])
        }
    }
}
