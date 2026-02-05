package com.vetdrugs.capacitorwidget

import android.content.Context
import android.content.Intent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import com.getcapacitor.Plugin
import com.getcapacitor.PluginCall
import com.getcapacitor.PluginMethod
import com.getcapacitor.annotation.CapacitorPlugin
import com.getcapacitor.JSObject
import com.google.gson.Gson

@CapacitorPlugin(name = "VetDrugsWidget")
class VetDrugsWidgetPlugin : Plugin() {

    @PluginMethod
    fun isSupported(call: PluginCall) {
        val ret = JSObject()
        ret.put("supported", true)
        call.resolve(ret)
    }

    @PluginMethod
    fun updateRECOVERWidget(call: PluginCall) {
        val weight = call.getDouble("weight") ?: 25.0
        val unit = call.getString("unit") ?: "kg"
        val species = call.getString("species") ?: "canine"

        try {
            // Save data to SharedPreferences
            val prefs = context.getSharedPreferences("RECOVERWidgetData", Context.MODE_PRIVATE)
            prefs.edit().apply {
                putString("weight", weight.toString())
                putString("unit", unit)
                putString("species", species)
                putLong("lastUpdated", System.currentTimeMillis())
                apply()
            }

            // Calculate and save drug doses
            val drugs = calculateRECOVERDrugs(weight, species)
            val drugsJson = Gson().toJson(drugs)
            prefs.edit().putString("drugs", drugsJson).apply()

            // Trigger widget update
            updateAllWidgets()

            val ret = JSObject()
            ret.put("success", true)
            call.resolve(ret)
        } catch (e: Exception) {
            call.reject("Failed to update widget", e)
        }
    }

    @PluginMethod
    fun updateSavedPagesWidget(call: PluginCall) {
        android.util.Log.d("VetDrugsWidget", "📄 ════════════════════════════════════════════════════")
        android.util.Log.d("VetDrugsWidget", "📄 updateSavedPagesWidget CALLED")

        val pagesArray = call.getArray("pages")

        if (pagesArray == null) {
            android.util.Log.e("VetDrugsWidget", "📄 ERROR: Pages array is null")
            call.reject("Pages array is required")
            return
        }

        android.util.Log.d("VetDrugsWidget", "📄 Received ${pagesArray.length()} pages from JavaScript")

        try {
            // Convert JSArray to List<Map>
            val pages = mutableListOf<Map<String, Any>>()
            for (i in 0 until pagesArray.length()) {
                val pageObj = pagesArray.getJSONObject(i)
                val name = pageObj.optString("name", "Page ${i + 1}")
                val id = pageObj.optString("id", java.util.UUID.randomUUID().toString())
                val drugCount = pageObj.optInt("drugCount", 0)

                // Create URL-encoded deep link
                val encodedName = java.net.URLEncoder.encode(name, "UTF-8")
                val url = pageObj.optString("url", "vetdrugs://savedpage/$encodedName")

                android.util.Log.d("VetDrugsWidget", "📄   Page $i: name='$name', id='$id', drugCount=$drugCount, url='$url'")

                pages.add(mapOf(
                    "id" to id,
                    "name" to name,
                    "url" to url,
                    "drugCount" to drugCount
                ))
            }

            // Save data to SharedPreferences
            val prefs = context.getSharedPreferences("SavedPagesWidgetData", Context.MODE_PRIVATE)
            val pagesJson = Gson().toJson(pages)

            android.util.Log.d("VetDrugsWidget", "📄 Pages JSON to save: $pagesJson")

            prefs.edit().apply {
                putString("pages", pagesJson)
                putInt("pageCount", pages.size)
                putLong("lastUpdated", System.currentTimeMillis())
                apply()
            }

            // Verify save
            val savedJson = prefs.getString("pages", "[]")
            android.util.Log.d("VetDrugsWidget", "📄 Verification - saved JSON: $savedJson")

            // Trigger widget update
            android.util.Log.d("VetDrugsWidget", "📄 Triggering widget update...")
            updateSavedPagesWidgets()

            android.util.Log.d("VetDrugsWidget", "📄 ════════════════════════════════════════════════════")
            android.util.Log.d("VetDrugsWidget", "📄 SUCCESS: Saved ${pages.size} pages")

            val ret = JSObject()
            ret.put("success", true)
            ret.put("pageCount", pages.size)
            call.resolve(ret)
        } catch (e: Exception) {
            android.util.Log.e("VetDrugsWidget", "📄 ERROR: ${e.message}", e)
            call.reject("Failed to update saved pages widget", e)
        }
    }

    @PluginMethod
    fun getSavedPagesData(call: PluginCall) {
        try {
            val prefs = context.getSharedPreferences("SavedPagesWidgetData", Context.MODE_PRIVATE)
            val pagesJson = prefs.getString("pages", "[]") ?: "[]"
            val pageCount = prefs.getInt("pageCount", 0)
            val lastUpdated = prefs.getLong("lastUpdated", 0)

            val ret = JSObject()
            ret.put("pages", pagesJson)
            ret.put("pageCount", pageCount)
            ret.put("lastUpdated", lastUpdated)
            call.resolve(ret)
        } catch (e: Exception) {
            call.reject("Failed to get saved pages data", e)
        }
    }

    @PluginMethod
    fun reloadWidgets(call: PluginCall) {
        try {
            updateAllWidgets()
            updateSavedPagesWidgets()
            val ret = JSObject()
            ret.put("success", true)
            call.resolve(ret)
        } catch (e: Exception) {
            call.reject("Failed to reload widgets", e)
        }
    }

    @PluginMethod
    fun getWidgetData(call: PluginCall) {
        try {
            val prefs = context.getSharedPreferences("RECOVERWidgetData", Context.MODE_PRIVATE)
            val weight = prefs.getString("weight", "25.0")?.toDouble() ?: 25.0
            val unit = prefs.getString("unit", "kg") ?: "kg"
            val species = prefs.getString("species", "canine") ?: "canine"
            val lastUpdated = prefs.getLong("lastUpdated", 0)

            val ret = JSObject()
            ret.put("weight", weight)
            ret.put("unit", unit)
            ret.put("species", species)
            ret.put("lastUpdated", lastUpdated)
            call.resolve(ret)
        } catch (e: Exception) {
            call.reject("Failed to get widget data", e)
        }
    }

    private fun updateAllWidgets() {
        val intent = Intent(context, RECOVERWidget::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
        }
        val ids = AppWidgetManager.getInstance(context).getAppWidgetIds(
            ComponentName(context, RECOVERWidget::class.java)
        )
        intent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        context.sendBroadcast(intent)
    }

    private fun updateSavedPagesWidgets() {
        val intent = Intent(context, SavedPagesWidget::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
        }
        val ids = AppWidgetManager.getInstance(context).getAppWidgetIds(
            ComponentName(context, SavedPagesWidget::class.java)
        )
        intent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        context.sendBroadcast(intent)
    }

    private fun calculateRECOVERDrugs(weightKg: Double, species: String): List<Map<String, Any>> {
        // RECOVER CPR drug calculations
        return listOf(
            mapOf(
                "name" to "Epinephrine",
                "dose" to String.format("%.2f mg", weightKg * 0.01),
                "route" to "IV/IT",
                "dosePerKg" to 0.01,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Vasopressin",
                "dose" to String.format("%.1f U", weightKg * 0.8),
                "route" to "IV/IT",
                "dosePerKg" to 0.8,
                "doseUnit" to "U"
            ),
            mapOf(
                "name" to "Atropine",
                "dose" to String.format("%.2f mg", weightKg * 0.04),
                "route" to "IV/IT",
                "dosePerKg" to 0.04,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Amiodarone",
                "dose" to String.format("%.1f mg", weightKg * 5.0),
                "route" to "IV",
                "dosePerKg" to 5.0,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Lidocaine",
                "dose" to String.format("%.1f mg", weightKg * 2.0),
                "route" to "IV",
                "dosePerKg" to 2.0,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Naloxone",
                "dose" to String.format("%.2f mg", weightKg * 0.04),
                "route" to "IV/IT/IM",
                "dosePerKg" to 0.04,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Atipamezole",
                "dose" to String.format("%.3f mg", weightKg * 0.05),
                "route" to "IV/IM",
                "dosePerKg" to 0.05,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Calcium Chloride",
                "dose" to String.format("%.1f mg", weightKg * 10.0),
                "route" to "IV",
                "dosePerKg" to 10.0,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Magnesium Sulfate",
                "dose" to String.format("%.1f mg", weightKg * 30.0),
                "route" to "IV",
                "dosePerKg" to 30.0,
                "doseUnit" to "mg"
            ),
            mapOf(
                "name" to "Sodium Bicarbonate",
                "dose" to String.format("%.1f mEq", weightKg * 1.0),
                "route" to "IV",
                "dosePerKg" to 1.0,
                "doseUnit" to "mEq"
            )
        )
    }
}
