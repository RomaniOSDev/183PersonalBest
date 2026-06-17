import SwiftUI

struct ActivityHeatmapView: View {
    let data: [HeatmapDay]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let weekdays = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "square.grid.3x3.fill")
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 30, height: 30)
                    .background(AppColors.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 8))
                Text("Activity Heatmap")
                    .font(.headline)
                    .foregroundStyle(AppColors.text)
                Spacer()
                Text("12 weeks")
                    .font(.caption)
                    .foregroundStyle(AppColors.secondary)
            }

            if data.isEmpty || data.allSatisfy({ $0.count == 0 }) {
                Text("No activity yet")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 24)
            } else {
                HStack(spacing: 4) {
                    ForEach(weekdays, id: \.self) { day in
                        Text(day)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(AppColors.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }

                let maxCount = data.map(\.count).max() ?? 1
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(data) { day in
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(cellGradient(count: day.count, maxCount: maxCount))
                            .frame(height: 18)
                            .accessibilityLabel("\(Formatters.shortDate.string(from: day.date)): \(day.count) records")
                    }
                }
            }

            HStack(spacing: 6) {
                Text("Less")
                    .font(.caption2)
                    .foregroundStyle(AppColors.secondary)
                ForEach([0, 1, 2, 3], id: \.self) { level in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(cellGradient(count: level, maxCount: 3))
                        .frame(width: 14, height: 14)
                }
                Text("More")
                    .font(.caption2)
                    .foregroundStyle(AppColors.secondary)
            }
        }
    }

    private func cellGradient(count: Int, maxCount: Int) -> LinearGradient {
        guard count > 0 else {
            return LinearGradient(
                colors: [Color.white.opacity(0.05), Color.white.opacity(0.09)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        let intensity = min(Double(count) / Double(Swift.max(maxCount, 1)), 1)
        return LinearGradient(
            colors: [
                AppColors.accent.opacity(0.25 + intensity * 0.35),
                AppColors.accent.opacity(0.45 + intensity * 0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
