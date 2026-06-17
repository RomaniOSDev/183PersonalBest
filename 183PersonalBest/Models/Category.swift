import Foundation

enum Category: String, CaseIterable, Codable, Identifiable {
    case strength = "Силовые"
    case cardio = "Кардио"
    case flexibility = "Гибкость"
    case running = "Бег"
    case cycling = "Велоспорт"
    case other = "Другое"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .strength: return "Strength"
        case .cardio: return "Cardio"
        case .flexibility: return "Flexibility"
        case .running: return "Running"
        case .cycling: return "Cycling"
        case .other: return "Other"
        }
    }
}
