import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var unit: String
    var category: Category
    var iconName: String
    var goal: Double?
    var periodicGoalValue: Double?
    var periodicGoalDeadline: Date?
    var note: String?
    var isFavorite: Bool
    var isPinned: Bool
    var isArchived: Bool
    var currentRecordValue: Double
    var currentRecordDate: Date
    var records: [Record]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        unit: String,
        category: Category,
        iconName: String,
        goal: Double? = nil,
        periodicGoalValue: Double? = nil,
        periodicGoalDeadline: Date? = nil,
        note: String? = nil,
        isFavorite: Bool = false,
        isPinned: Bool = false,
        isArchived: Bool = false,
        currentRecordValue: Double = 0,
        currentRecordDate: Date = Date(),
        records: [Record] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.unit = unit
        self.category = category
        self.iconName = iconName
        self.goal = goal
        self.periodicGoalValue = periodicGoalValue
        self.periodicGoalDeadline = periodicGoalDeadline
        self.note = note
        self.isFavorite = isFavorite
        self.isPinned = isPinned
        self.isArchived = isArchived
        self.currentRecordValue = currentRecordValue
        self.currentRecordDate = currentRecordDate
        self.records = records
        self.createdAt = createdAt
        normalizeCurrentRecord()
    }

    enum CodingKeys: String, CodingKey {
        case id, name, unit, category, iconName, goal, note, isFavorite
        case periodicGoalValue, periodicGoalDeadline
        case isPinned, isArchived
        case currentRecordValue, currentRecordDate, records, createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        unit = try container.decode(String.self, forKey: .unit)
        category = try container.decode(Category.self, forKey: .category)
        iconName = try container.decode(String.self, forKey: .iconName)
        goal = try container.decodeIfPresent(Double.self, forKey: .goal)
        periodicGoalValue = try container.decodeIfPresent(Double.self, forKey: .periodicGoalValue)
        periodicGoalDeadline = try container.decodeIfPresent(Date.self, forKey: .periodicGoalDeadline)
        note = try container.decodeIfPresent(String.self, forKey: .note)
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        isArchived = try container.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        currentRecordValue = try container.decode(Double.self, forKey: .currentRecordValue)
        currentRecordDate = try container.decode(Date.self, forKey: .currentRecordDate)
        records = try container.decode([Record].self, forKey: .records)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        normalizeCurrentRecord()
    }

    var lastRecord: Record? {
        records.sorted { $0.date > $1.date }.first
    }

    var periodicGoalProgress: Double? {
        guard let target = periodicGoalValue, target > 0 else { return nil }
        return min(currentRecordValue / target, 1)
    }

    mutating func normalizeCurrentRecord() {
        guard let best = records.max(by: { $0.value < $1.value }) else {
            currentRecordValue = 0
            currentRecordDate = createdAt
            return
        }
        currentRecordValue = best.value
        currentRecordDate = best.date
    }
}

struct AddRecordResult {
    let isNewPR: Bool
    let reachedGoal: Bool
    let reachedPeriodicGoal: Bool
}
