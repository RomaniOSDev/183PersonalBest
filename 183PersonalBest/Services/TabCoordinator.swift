import Combine
import Foundation

@MainActor
final class TabCoordinator: ObservableObject {
    enum Tab: Int {
        case home = 0
        case exercises = 1
        case stats = 2
        case settings = 3
    }

    @Published var selectedTab = Tab.home.rawValue

    func select(_ tab: Tab) {
        selectedTab = tab.rawValue
    }
}
