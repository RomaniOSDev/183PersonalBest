import Foundation

struct Record: Identifiable, Codable, Hashable {
    let id: UUID
    var value: Double
    var date: Date
    var note: String?
    var tags: [String]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        value: Double,
        date: Date,
        note: String? = nil,
        tags: [String] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.value = value
        self.date = date
        self.note = note
        self.tags = tags
        self.createdAt = createdAt
    }
}
