import Foundation

struct Achievement: Identifiable {
    let id = UUID()
    let emoji: String
    let title: String
    let isUnlocked: Bool
}
