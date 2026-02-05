import WidgetKit
import SwiftUI

/**
 * RECOVER Emergency Widget Entry Point
 * This file should be added to your Widget Extension target in Xcode
 */

// MARK: - Widget Entry

struct RECOVEREntry: TimelineEntry {
    let date: Date
    let weight: Double
    let unit: String
    let species: String
    let drugs: [[String: Any]]
}

// MARK: - Timeline Provider

struct RECOVERProvider: TimelineProvider {

    func placeholder(in context: Context) -> RECOVEREntry {
        RECOVEREntry(
            date: Date(),
            weight: 25.0,
            unit: "kg",
            species: "canine",
            drugs: RECOVERData.calculateAllDoses(weightKg: 25.0)
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (RECOVEREntry) -> ()) {
        let entry = loadEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RECOVEREntry>) -> ()) {
        let entry = loadEntry()

        // Update timeline every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }

    /// Load entry from shared storage or use defaults
    private func loadEntry() -> RECOVEREntry {
        // Try to load from shared storage
        if let data = SharedDataManager.loadRECOVERData() {
            return RECOVEREntry(
                date: Date(),
                weight: data["weight"] as? Double ?? 25.0,
                unit: data["unit"] as? String ?? "kg",
                species: data["species"] as? String ?? "canine",
                drugs: data["drugs"] as? [[String: Any]] ?? []
            )
        }

        // Default: 25 kg canine
        return RECOVEREntry(
            date: Date(),
            weight: 25.0,
            unit: "kg",
            species: "canine",
            drugs: RECOVERData.calculateAllDoses(weightKg: 25.0)
        )
    }
}

// MARK: - Widget Configuration

@main
struct VetDrugsRECOVERWidget: Widget {
    let kind: String = "VetDrugsRECOVERWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RECOVERProvider()) { entry in
            if #available(iOS 17.0, *) {
                RECOVERWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                RECOVERWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("RECOVER CPR")
        .description("Emergency CPR drug doses for quick reference")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Preview

struct VetDrugsRECOVERWidget_Previews: PreviewProvider {
    static var previews: some View {
        let sampleEntry = RECOVEREntry(
            date: Date(),
            weight: 25.0,
            unit: "kg",
            species: "canine",
            drugs: RECOVERData.calculateAllDoses(weightKg: 25.0)
        )

        Group {
            RECOVERWidgetView(entry: sampleEntry)
                .previewContext(WidgetPreviewContext(family: .systemSmall))
                .previewDisplayName("Small")

            RECOVERWidgetView(entry: sampleEntry)
                .previewContext(WidgetPreviewContext(family: .systemMedium))
                .previewDisplayName("Medium")

            RECOVERWidgetView(entry: sampleEntry)
                .previewContext(WidgetPreviewContext(family: .systemLarge))
                .previewDisplayName("Large")
        }
    }
}
