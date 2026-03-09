import WidgetKit
import SwiftUI

struct WeatherEntry: TimelineEntry {
    let date: Date
    let city: String
    let temperature: String
    let description: String
    let humidity: String
    let wind: String
    let feelsLike: String
    let emoji: String
    let weatherMain: String
}

struct WeatherData {
    static let appGroup = "group.com.murathanbayar.weatherapp"
    static func load() -> WeatherEntry {
        let defaults = UserDefaults(suiteName: appGroup)
        return WeatherEntry(
            date: Date(),
            city: defaults?.string(forKey: "city") ?? "İstanbul",
            temperature: defaults?.string(forKey: "temperature") ?? "--°C",
            description: defaults?.string(forKey: "description") ?? "Bilinmiyor",
            humidity: defaults?.string(forKey: "humidity") ?? "--%",
            wind: defaults?.string(forKey: "wind") ?? "-- m/s",
            feelsLike: defaults?.string(forKey: "feels_like") ?? "--°C",
            emoji: defaults?.string(forKey: "emoji") ?? "🌤️",
            weatherMain: defaults?.string(forKey: "weather_main") ?? "clear"
        )
    }
}

func gradientColors(for main: String) -> [Color] {
    switch main.lowercased() {
    case "clear":               return [Color(hex: "1E90FF"), Color(hex: "87CEEB")]
    case "clouds":              return [Color(hex: "4A5568"), Color(hex: "718096")]
    case "rain", "drizzle":     return [Color(hex: "2C3E50"), Color(hex: "3498DB")]
    case "thunderstorm":        return [Color(hex: "1a1a2e"), Color(hex: "16213e")]
    case "snow":                return [Color(hex: "B0C4DE"), Color(hex: "E0E8F0")]
    case "mist", "fog", "haze": return [Color(hex: "6B7280"), Color(hex: "9CA3AF")]
    default:                    return [Color(hex: "1E90FF"), Color(hex: "87CEEB")]
    }
}

struct WeatherProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: Date(), city: "İstanbul", temperature: "18°C",
                     description: "açık", humidity: "%65", wind: "4 m/s",
                     feelsLike: "16°C", emoji: "☀️", weatherMain: "clear")
    }
    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        completion(WeatherData.load())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        let entry = WeatherData.load()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Small Widget
struct SmallWeatherView: View {
    let entry: WeatherEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Şehir - üst
            HStack(spacing: 3) {
                Image(systemName: "location.fill")
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.8))
                Text(entry.city)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }

            Spacer()

            // Emoji + sıcaklık yan yana
            HStack(alignment: .center, spacing: 4) {
                Text(entry.emoji)
                    .font(.system(size: 32))
                Text(entry.temperature)
                    .font(.system(size: 30, weight: .thin))
                    .foregroundColor(.white)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
            }

            Spacer().frame(height: 6)

            // Açıklama
            Text(entry.description.capitalized)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
                .lineLimit(1)

            Spacer().frame(height: 6)

            // Alt detaylar
            HStack(spacing: 0) {
                SmallDetailItem(icon: "drop.fill", value: entry.humidity)
                Spacer()
                SmallDetailItem(icon: "wind", value: entry.wind)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct SmallDetailItem: View {
    let icon: String
    let value: String
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9))
                .foregroundColor(.white.opacity(0.7))
            Text(value)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.white.opacity(0.85))
        }
    }
}

// MARK: - Medium Widget
struct MediumWeatherView: View {
    let entry: WeatherEntry
    var body: some View {
        HStack(spacing: 0) {
            // SOL
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 3) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.8))
                    Text(entry.city)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                }

                Spacer()

                Text(entry.emoji)
                    .font(.system(size: 46))

                Spacer().frame(height: 2)

                Text(entry.temperature)
                    .font(.system(size: 36, weight: .thin))
                    .foregroundColor(.white)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)

                Spacer().frame(height: 3)

                Text(entry.description.capitalized)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

            // AYRAÇ
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 0.5)
                .padding(.vertical, 14)

            // SAĞ
            VStack(alignment: .leading, spacing: 0) {
                MedDetailRow(icon: "thermometer.medium", label: "Hissedilen", value: entry.feelsLike)
                Spacer()
                MedDetailRow(icon: "drop.fill", label: "Nem", value: entry.humidity)
                Spacer()
                MedDetailRow(icon: "wind", label: "Rüzgar", value: entry.wind)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MedDetailRow: View {
    let icon: String
    let label: String
    let value: String
    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 28, height: 28)
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.9))
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.6))
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Entry View
struct WeatherWidgetEntryView: View {
    var entry: WeatherEntry
    @Environment(\.widgetFamily) var family
    var body: some View {
        switch family {
        case .systemSmall:  SmallWeatherView(entry: entry)
        case .systemMedium: MediumWeatherView(entry: entry)
        default:            SmallWeatherView(entry: entry)
        }
    }
}

struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherProvider()) { entry in
            WeatherWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: gradientColors(for: entry.weatherMain),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Hava Durumu")
        .description("Anlık hava durumunu ana ekranınızda görün.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

#Preview(as: .systemSmall) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: Date(), city: "Barbaros", temperature: "17°C",
                 description: "açık", humidity: "%41", wind: "0 m/s",
                 feelsLike: "16°C", emoji: "☀️", weatherMain: "clear")
}
