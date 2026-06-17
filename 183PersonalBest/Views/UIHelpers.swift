import SwiftUI

enum AppColors {
    static let background = Color("BackgroundPrimary")
    static let accent = Color("AccentPrimary")
    static let secondary = Color("SecondaryElement")
    static let text = Color("PrimaryText")
}

enum Formatters {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

extension Double {
    func asRecordString() -> String {
        if truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(self))
        }
        return String(format: "%.2f", self)
    }
}

extension Character {
    var isEmoji: Bool {
        unicodeScalars.contains { scalar in
            scalar.properties.isEmoji && (scalar.value > 0x238C || unicodeScalars.count > 1)
        }
    }
}

extension String {
    var isSingleEmoji: Bool {
        guard count == 1, let character = first else { return false }
        return character.isEmoji
    }
}

struct PRBannerView: View {
    let message: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title3)
                .foregroundStyle(.black)
            Text(message)
                .font(.subheadline.bold())
                .foregroundStyle(.black)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppGradients.accentButton, in: Capsule())
        .overlay { Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1) }
        .shadow(color: AppColors.accent.opacity(0.4), radius: 6, x: 0, y: 3)
        .padding(.horizontal)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
