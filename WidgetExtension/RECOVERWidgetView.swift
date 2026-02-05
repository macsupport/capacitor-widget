import SwiftUI
import WidgetKit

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
        ZStack {
            // Background gradient (red emergency theme)
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.9, green: 0.2, blue: 0.2),
                    Color(red: 0.7, green: 0.1, blue: 0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 6) {
                // Header
                HStack {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text("RECOVER")
                        .font(.system(size: 14, weight: .bold))
                        .lineLimit(1)
                }
                .foregroundColor(.white)

                // Weight
                VStack(spacing: 2) {
                    Text(speciesIcon)
                        .font(.system(size: 24))
                    Text("\(entry.weight, specifier: "%.1f") \(entry.unit)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }

                Spacer()

                // Top 2 drugs
                if entry.drugs.count > 0 {
                    DrugRowCompact(drug: entry.drugs[0])
                }
                if entry.drugs.count > 1 {
                    DrugRowCompact(drug: entry.drugs[1])
                }
            }
            .padding(12)
        }
    }

    var speciesIcon: String {
        entry.species == "canine" ? "🐕" : "🐱"
    }
}

// MARK: - Medium Widget (4x2)

struct MediumWidgetView: View {
    let entry: RECOVEREntry

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.9, green: 0.2, blue: 0.2),
                    Color(red: 0.7, green: 0.1, blue: 0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 8) {
                // Header
                HStack {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16, weight: .bold))
                    Text("RECOVER CPR")
                        .font(.system(size: 14, weight: .bold))
                    Spacer()
                    Text("\(speciesIcon) \(entry.weight, specifier: "%.1f") \(entry.unit)")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(.white)

                Divider()
                    .background(Color.white.opacity(0.5))

                // Top 4 drugs
                VStack(spacing: 6) {
                    ForEach(0..<min(4, entry.drugs.count), id: \.self) { index in
                        DrugRowMedium(drug: entry.drugs[index])
                    }
                }

                Spacer()
            }
            .padding(12)
        }
    }

    var speciesIcon: String {
        entry.species == "canine" ? "🐕" : "🐱"
    }
}

// MARK: - Large Widget (4x4)

struct LargeWidgetView: View {
    let entry: RECOVEREntry

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.9, green: 0.2, blue: 0.2),
                    Color(red: 0.7, green: 0.1, blue: 0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 10) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 18, weight: .bold))
                            Text("RECOVER CPR")
                                .font(.system(size: 16, weight: .bold))
                        }
                        Text("Emergency Drug Doses")
                            .font(.system(size: 11))
                            .opacity(0.9)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(speciesIcon) \(speciesName)")
                            .font(.system(size: 14, weight: .semibold))
                        Text("\(entry.weight, specifier: "%.1f") \(entry.unit)")
                            .font(.system(size: 13, weight: .semibold))
                    }
                }
                .foregroundColor(.white)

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
                Text("Tap to open VetDrugs")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(14)
        }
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
            Text(drugName)
                .font(.system(size: 12, weight: .medium))
                .lineLimit(1)
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text(drugDose)
                    .font(.system(size: 12, weight: .bold))
                Text(drugRoute)
                    .font(.system(size: 9))
                    .opacity(0.8)
            }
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
