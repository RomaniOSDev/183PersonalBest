import Foundation

enum AppLinks {
    case privacyPolicy
    case termsOfUse

    var urlString: String {
        switch self {
        case .privacyPolicy:
            return "https://www.termsfeed.com/live/6825d966-cdd3-4d54-b85d-81ac9ac9c502"
        case .termsOfUse:
            return "https://www.termsfeed.com/live/fe5d8249-e4a0-47f6-8b26-fc3b24234ba0"
        }
    }

    var title: String {
        switch self {
        case .privacyPolicy:
            return "Privacy Policy"
        case .termsOfUse:
            return "Terms of Use"
        }
    }

    var icon: String {
        switch self {
        case .privacyPolicy:
            return "hand.raised.fill"
        case .termsOfUse:
            return "doc.text.fill"
        }
    }
}
