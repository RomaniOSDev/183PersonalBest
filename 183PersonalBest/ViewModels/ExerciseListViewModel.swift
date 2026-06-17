import Foundation
import Combine

@MainActor
final class ExerciseListViewModel: ObservableObject {
    enum SortOption: String, CaseIterable, Identifiable {
        case dateAdded
        case name
        case recordDescending

        var id: String { rawValue }

        var title: String {
            switch self {
            case .dateAdded: return "Date Added"
            case .name: return "Name"
            case .recordDescending: return "Best Record"
            }
        }
    }

    @Published var searchText = ""
    @Published var sortOption: SortOption = .dateAdded
    @Published var showFavoritesOnly = false
    @Published var showArchived = false

    func filteredExercises(from exercises: [Exercise]) -> [Exercise] {
        var result = exercises.filter { $0.isArchived == showArchived }

        if showFavoritesOnly {
            result = result.filter(\.isFavorite)
        }

        if searchText.isEmpty == false {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }

        switch sortOption {
        case .dateAdded:
            result.sort { lhs, rhs in
                if lhs.isPinned != rhs.isPinned { return lhs.isPinned && !rhs.isPinned }
                return lhs.createdAt > rhs.createdAt
            }
        case .name:
            result.sort { lhs, rhs in
                if lhs.isPinned != rhs.isPinned { return lhs.isPinned && !rhs.isPinned }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        case .recordDescending:
            result.sort { lhs, rhs in
                if lhs.isPinned != rhs.isPinned { return lhs.isPinned && !rhs.isPinned }
                return lhs.currentRecordValue > rhs.currentRecordValue
            }
        }

        return result
    }
}
