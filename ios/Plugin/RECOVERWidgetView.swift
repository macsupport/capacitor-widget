import SwiftUI
import WidgetKit

/**
 * RECOVER Entry Definition
 * Required for RECOVER Widget Views
 */
struct RECOVEREntry: TimelineEntry {
    let date: Date
    let weight: Double
    let unit: String
    let species: String
    let drugs: [[String: Any]]
}

/**
 * RECOVER Widget SwiftUI Views
 * Supports small, medium, and large widget sizes
 */
struct RECOVERWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: RECOVEREntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            MediumWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget (2x2)

struct SmallWidgetView: View {
    let entry: RECOVEREntry

    var body: some View {
        if #available(iOS 17.0, *) {
            // iOS 17+ with containerBackground
            contentView
                .containerBackground(for: .widget) {
                    backgroundGradient
                }
        } else {
            // iOS 16 with ZStack background
            ZStack {
                backgroundGradient
                    .edgesIgnoringSafeArea(.all)
                contentView
            }
        }
    }

    private var contentView: some View {
        VStack(spacing: 4) {
            // Compact Header: Icon + Weight on one line
            HStack {
                Text(speciesIcon)
                    .font(.system(size: 15))
                Text("\(entry.weight, specifier: "%.1f") \(entry.unit)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "heart.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.9, green: 0.2, blue: 0.2))
                Text("CPR")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.9, green: 0.2, blue: 0.2))
            }

            Divider()
                .background(Color.white.opacity(0.5))

            // Top 6 drugs with compact layout
            VStack(spacing: 2) {
                ForEach(0..<min(8, entry.drugs.count), id: \.self) { index in
                    DrugRowCompact(drug: entry.drugs[index])
                }
            }

            Spacer()
        }
        .padding(4)
        .widgetURL(URL(string: "vetdrugs://recover"))
    }

    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.9, green: 0.2, blue: 0.2),
                Color(red: 0.7, green: 0.1, blue: 0.1)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var speciesIcon: String {
        entry.species == "canine" ? "🐕" : "🐱"
    }
}

// MARK: - Medium Widget (4x2)

struct MediumWidgetView: View {
    let entry: RECOVEREntry

    var body: some View {
        if #available(iOS 17.0, *) {
            contentView
                .containerBackground(for: .widget) {
                    backgroundGradient
                }
        } else {
            ZStack {
                backgroundGradient
                    .edgesIgnoringSafeArea(.all)
                contentView
            }
        }
    }

    private var contentView: some View {
        VStack(spacing: 3) {
            // Compact Header
            HStack(spacing: 4) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.9, green: 0.2, blue: 0.2))
                Text("RECOVER CPR")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.9, green: 0.2, blue: 0.2))
                Spacer()
                Text("\(speciesIcon) \(entry.weight, specifier: "%.1f") \(entry.unit)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
            }

            Divider()
                .background(Color.white.opacity(0.5))
                .padding(.bottom, 1)

            // Top 8 drugs with compact 3-column layout
            VStack(spacing: 3) {
                ForEach(0..<min(8, entry.drugs.count), id: \.self) { index in
                    DrugRowMedium(drug: entry.drugs[index])
                }
            }

            Spacer()
        }
        .padding(EdgeInsets(top: 6, leading: 8, bottom: 8, trailing: 8))
        .widgetURL(URL(string: "vetdrugs://recover"))
    }

    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.9, green: 0.2, blue: 0.2),
                Color(red: 0.7, green: 0.1, blue: 0.1)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var speciesIcon: String {
        entry.species == "canine" ? "🐕" : "🐱"
    }
}

// MARK: - Large Widget (4x4)

struct LargeWidgetView: View {
    let entry: RECOVEREntry

    var body: some View {
        if #available(iOS 17.0, *) {
            contentView
                .containerBackground(for: .widget) {
                    backgroundGradient
                }
        } else {
            ZStack {
                backgroundGradient
                    .edgesIgnoringSafeArea(.all)
                contentView
            }
        }
    }

    private var contentView: some View {
        VStack(spacing: 10) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red: 0.9, green: 0.2, blue: 0.2))
                        Text("RECOVER CPR")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(red: 0.9, green: 0.2, blue: 0.2))
                    }
                    Text("Emergency Drug Doses")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .opacity(0.9)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(speciesIcon) \(speciesName)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text("\(entry.weight, specifier: "%.1f") \(entry.unit)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                }
            }

            Divider()
                .background(Color.white.opacity(0.5))

            // All drugs (up to 10)
            VStack(spacing: 5) {
                ForEach(0..<min(10, entry.drugs.count), id: \.self) { index in
                    DrugRowLarge(drug: entry.drugs[index])
                }
            }

            Spacer()

            // Footer
            Text("Tap to open RECOVER drugs")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(14)
        .widgetURL(URL(string: "vetdrugs://recover"))
    }

    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.9, green: 0.2, blue: 0.2),
                Color(red: 0.7, green: 0.1, blue: 0.1)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var speciesIcon: String {
        entry.species == "canine" ? "🐕" : "🐱"
    }

    var speciesName: String {
        entry.species == "canine" ? "Canine" : "Feline"
    }
}

// MARK: - Drug Row Components

struct DrugRowCompact: View {
    let drug: [String: Any]

    var body: some View {
        HStack(spacing: 4) {
            Text(drugName)
                .font(.system(size: 11, weight: .semibold))
                .lineLimit(1)
            Spacer()
            Text(drugDose)
                .font(.system(size: 11, weight: .bold))
                .lineLimit(1)
        }
        .foregroundColor(.white)
    }

    var drugName: String {
        drug["name"] as? String ?? ""
    }

    var drugDose: String {
        drug["dose"] as? String ?? ""
    }
}

struct DrugRowMedium: View {
    let drug: [String: Any]

    var body: some View {
        HStack(spacing: 6) {
            // Drug name
            Text(drugName)
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Dose
            Text(drugDose)
                .font(.system(size: 11, weight: .bold))
                .lineLimit(1)
                .frame(width: 60, alignment: .trailing)

            // Route
            Text(drugRoute)
                .font(.system(size: 10))
                .opacity(0.85)
                .lineLimit(1)
                .frame(width: 50, alignment: .trailing)
        }
        .foregroundColor(.white)
    }

    var drugName: String {
        drug["name"] as? String ?? ""
    }

    var drugDose: String {
        drug["dose"] as? String ?? ""
    }

    var drugRoute: String {
        "(\(drug["route"] as? String ?? ""))"
    }
}

struct DrugRowLarge: View {
    let drug: [String: Any]

    var body: some View {
        HStack(spacing: 8) {
            // Drug name
            Text(drugName)
                .font(.system(size: 13, weight: .medium))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()

            // Dose
            Text(drugDose)
                .font(.system(size: 13, weight: .bold))
                .lineLimit(1)

            // Route
            Text(drugRoute)
                .font(.system(size: 11))
                .opacity(0.85)
                .lineLimit(1)
                .frame(width: 60, alignment: .trailing)
        }
        .foregroundColor(.white)
    }

    var drugName: String {
        drug["name"] as? String ?? ""
    }

    var drugDose: String {
        drug["dose"] as? String ?? ""
    }

    var drugRoute: String {
        "(\(drug["route"] as? String ?? ""))"
    }
}

// MARK: - iOS 16 Widget Background Extension
extension View {
    func widgetBackground(_ backgroundView: some View) -> some View {
        if #available(iOS 17.0, *) {
            return containerBackground(for: .widget) {
                backgroundView
            }
        } else {
            return background(backgroundView)
        }
    }
}
