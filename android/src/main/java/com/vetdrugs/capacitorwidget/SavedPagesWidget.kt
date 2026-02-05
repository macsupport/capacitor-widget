package com.vetdrugs.capacitorwidget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken

class SavedPagesWidget : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            try {
                updateAppWidget(context, appWidgetManager, appWidgetId)
            } catch (e: Exception) {
                android.util.Log.e("SavedPagesWidget", "Error updating widget: ${e.message}", e)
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
                android.util.Log.d("SavedPagesWidget", "Starting widget update for ID: $appWidgetId")

                // Load data from SharedPreferences
                val prefs = context.getSharedPreferences("SavedPagesWidgetData", Context.MODE_PRIVATE)
                val pagesJson = prefs.getString("pages", "[]") ?: "[]"

                android.util.Log.d("SavedPagesWidget", "Loaded pages JSON: $pagesJson")

                val pages: List<Map<String, Any>> = try {
                    Gson().fromJson(pagesJson, object : TypeToken<List<Map<String, Any>>>() {}.type)
                } catch (e: Exception) {
                    android.util.Log.e("SavedPagesWidget", "Error parsing pages JSON", e)
                    emptyList()
                }

                // Determine widget size and layout
                val widgetOptions = appWidgetManager.getAppWidgetOptions(appWidgetId)
                val minWidth = widgetOptions.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                val minHeight = widgetOptions.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)

                android.util.Log.d("SavedPagesWidget", "Widget size: ${minWidth}x${minHeight}")

                // Select layout based on widget size
                val layoutId = when {
                    minWidth >= 250 && minHeight >= 250 -> R.layout.widget_saved_pages_large
                    minWidth >= 140 -> R.layout.widget_saved_pages_medium
                    else -> R.layout.widget_saved_pages_small
                }

                android.util.Log.d("SavedPagesWidget", "Using layout ID: $layoutId")

                // Create RemoteViews
                val views = RemoteViews(context.packageName, layoutId)

                // Set page count
                views.setTextViewText(R.id.widget_page_count, "${pages.size} pages")

                // Determine max pages based on layout
                val maxPages = when (layoutId) {
                    R.layout.widget_saved_pages_small -> 4
                    R.layout.widget_saved_pages_medium -> 6
                    else -> 10
                }

                // Set page links
                for (i in 0 until maxPages) {
                    val pageNameId = context.resources.getIdentifier("page_${i}_name", "id", context.packageName)
                    val pageRowId = context.resources.getIdentifier("page_${i}_row", "id", context.packageName)

                    if (i < pages.size && pageNameId != 0) {
                        val page = pages[i]
                        val pageName = page["name"]?.toString() ?: "Page ${i + 1}"
                        val pageUrl = page["url"]?.toString() ?: "vetdrugs://home"
                        val drugCount = (page["drugCount"] as? Number)?.toInt() ?: 0

                        // Display name with drug count
                        val displayText = if (drugCount > 0) "$pageName ($drugCount)" else pageName
                        views.setTextViewText(pageNameId, displayText)

                        // Show the row
                        if (pageRowId != 0) {
                            views.setViewVisibility(pageRowId, View.VISIBLE)
                        }

                        // Set up deep link for this page row
                        android.util.Log.d("SavedPagesWidget", "📄 Setting up click for page $i: '$pageName' -> $pageUrl")
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            data = android.net.Uri.parse(pageUrl)
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                            setPackage(context.packageName) // Ensure it opens our app specifically
                        }
                        android.util.Log.d("SavedPagesWidget", "📄 Intent package: ${context.packageName}, URI: ${intent.data}")
                        val pendingIntent = PendingIntent.getActivity(
                            context, i, intent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        if (pageRowId != 0) {
                            views.setOnClickPendingIntent(pageRowId, pendingIntent)
                            android.util.Log.d("SavedPagesWidget", "📄 Click handler set for page row $i")
                        }
                    } else {
                        // Hide unused page slots
                        if (pageRowId != 0) {
                            views.setViewVisibility(pageRowId, View.GONE)
                        }
                        if (pageNameId != 0) {
                            views.setTextViewText(pageNameId, "")
                        }
                    }
                }

                // Show/hide empty state
                val emptyStateId = context.resources.getIdentifier("empty_state", "id", context.packageName)
                val pagesContainerId = context.resources.getIdentifier("pages_container", "id", context.packageName)

                if (pages.isEmpty()) {
                    if (emptyStateId != 0) views.setViewVisibility(emptyStateId, View.VISIBLE)
                    if (pagesContainerId != 0) views.setViewVisibility(pagesContainerId, View.GONE)
                } else {
                    if (emptyStateId != 0) views.setViewVisibility(emptyStateId, View.GONE)
                    if (pagesContainerId != 0) views.setViewVisibility(pagesContainerId, View.VISIBLE)
                }

                // Set up default deep link for widget container (opens app home)
                val defaultIntent = Intent(Intent.ACTION_VIEW).apply {
                    data = android.net.Uri.parse("vetdrugs://home")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                val defaultPendingIntent = PendingIntent.getActivity(
                    context, 100, defaultIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_container, defaultPendingIntent)

                android.util.Log.d("SavedPagesWidget", "About to update widget")
                appWidgetManager.updateAppWidget(appWidgetId, views)
                android.util.Log.d("SavedPagesWidget", "Widget updated successfully")

            } catch (e: Exception) {
                android.util.Log.e("SavedPagesWidget", "Fatal error in updateAppWidget", e)
                // Create a simple error view as fallback
                try {
                    val errorViews = RemoteViews(context.packageName, android.R.layout.simple_list_item_1)
                    errorViews.setTextViewText(android.R.id.text1, "Widget Error: ${e.message}")
                    appWidgetManager.updateAppWidget(appWidgetId, errorViews)
                } catch (fallbackError: Exception) {
                    android.util.Log.e("SavedPagesWidget", "Even fallback failed", fallbackError)
                }
            }
        }
    }
}
