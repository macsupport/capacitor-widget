package com.vetdrugs.capacitorwidget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken

class RECOVERWidget : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            try {
                updateAppWidget(context, appWidgetManager, appWidgetId)
            } catch (e: Exception) {
                android.util.Log.e("RECOVERWidget", "Error updating widget: ${e.message}", e)
            }
        }
    }

    companion object {
        internal fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            try {
                android.util.Log.d("RECOVERWidget", "Starting widget update for ID: $appWidgetId")

                // Load data from SharedPreferences
                val prefs = context.getSharedPreferences("RECOVERWidgetData", Context.MODE_PRIVATE)
                val weight = prefs.getString("weight", "25.0") ?: "25.0"
                val unit = prefs.getString("unit", "kg") ?: "kg"
                val species = prefs.getString("species", "canine") ?: "canine"
                val drugsJson = prefs.getString("drugs", "[]") ?: "[]"

                android.util.Log.d("RECOVERWidget", "Loaded prefs: weight=$weight, unit=$unit, species=$species")

                val drugs: List<Map<String, Any>> = try {
                    Gson().fromJson(drugsJson, object : TypeToken<List<Map<String, Any>>>() {}.type)
                } catch (e: Exception) {
                    android.util.Log.e("RECOVERWidget", "Error parsing drugs JSON", e)
                    emptyList()
                }

                // Determine widget size and layout
                val widgetOptions = appWidgetManager.getAppWidgetOptions(appWidgetId)
                val minWidth = widgetOptions.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                val minHeight = widgetOptions.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)

                android.util.Log.d("RECOVERWidget", "Widget size: ${minWidth}x${minHeight}")

                // Determine species display based on species value
                val speciesIcon = when(species.lowercase()) {
                    "canine" -> "🐕"
                    "feline" -> "🐈"
                    "avian" -> "🦜"
                    "equine" -> "🐴"
                    else -> "🐕"
                }

                val speciesName = when(species.lowercase()) {
                    "canine" -> "Canine"
                    "feline" -> "Feline"
                    "avian" -> "Avian"
                    "equine" -> "Equine"
                    else -> "Canine"
                }

                // Select layout based on widget size
                // Adjusted thresholds to better match actual widget placement sizes
                val layoutId = when {
                    minWidth >= 250 && minHeight >= 250 -> R.layout.widget_recover_large
                    minWidth >= 140 -> R.layout.widget_recover_medium  // Lowered from 180dp to 140dp
                    else -> R.layout.widget_recover_small
                }

                android.util.Log.d("RECOVERWidget", "Using layout ID: $layoutId, package: ${context.packageName}")

                // Create RemoteViews
                val views = RemoteViews(context.packageName, layoutId)
                android.util.Log.d("RECOVERWidget", "RemoteViews created successfully")

                // Set header data
                views.setTextViewText(R.id.widget_weight, "$weight $unit")
                views.setTextViewText(R.id.widget_species_icon, speciesIcon)

                // For large widget, also set species name
                if (layoutId == R.layout.widget_recover_large) {
                    views.setTextViewText(R.id.widget_species_name, speciesName)
                }

                // Set drug data (up to widget capacity)
                val maxDrugs = when (layoutId) {
                    R.layout.widget_recover_small -> 6
                    R.layout.widget_recover_medium -> 8
                    else -> 10
                }

                for (i in 0 until maxDrugs) {
                    val drugNameId = context.resources.getIdentifier("drug_${i}_name", "id", context.packageName)
                    val drugDoseId = context.resources.getIdentifier("drug_${i}_dose", "id", context.packageName)
                    val drugRouteId = context.resources.getIdentifier("drug_${i}_route", "id", context.packageName)

                    if (i < drugs.size && drugNameId != 0 && drugDoseId != 0) {
                        val drug = drugs[i]
                        views.setTextViewText(drugNameId, drug["name"] as? String ?: "")
                        views.setTextViewText(drugDoseId, drug["dose"] as? String ?: "")

                        // Set route for medium and large widgets
                        if (layoutId != R.layout.widget_recover_small && drugRouteId != 0) {
                            views.setTextViewText(drugRouteId, "(${drug["route"] as? String ?: ""})")
                        }
                    } else {
                        // Clear unused drug slots
                        if (drugNameId != 0) views.setTextViewText(drugNameId, "")
                        if (drugDoseId != 0) views.setTextViewText(drugDoseId, "")
                        if (layoutId != R.layout.widget_recover_small && drugRouteId != 0) {
                            views.setTextViewText(drugRouteId, "")
                        }
                    }
                }

            // Set up deep link
            val intent = Intent(Intent.ACTION_VIEW).apply {
                data = android.net.Uri.parse("vetdrugs://recover")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)

            android.util.Log.d("RECOVERWidget", "About to update widget")
            appWidgetManager.updateAppWidget(appWidgetId, views)
            android.util.Log.d("RECOVERWidget", "Widget updated successfully")

            } catch (e: Exception) {
                android.util.Log.e("RECOVERWidget", "Fatal error in updateAppWidget", e)
                // Create a simple error view as fallback
                try {
                    val errorViews = RemoteViews(context.packageName, android.R.layout.simple_list_item_1)
                    errorViews.setTextViewText(android.R.id.text1, "Widget Error: ${e.message}")
                    appWidgetManager.updateAppWidget(appWidgetId, errorViews)
                } catch (fallbackError: Exception) {
                    android.util.Log.e("RECOVERWidget", "Even fallback failed", fallbackError)
                }
            }
        }
    }
}
