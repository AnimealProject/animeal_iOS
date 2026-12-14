import UIKit

// MARK: - View
protocol MoreViewable: AnyObject {
    func applySections(_ sections: [MoreSectionView])
    func applyLogoutButton(isVisible: Bool)
}

// MARK: - ViewModel
typealias MoreViewModelProtocol = MoreViewModelLifeCycle
    & MoreViewInteraction
    & MoreViewState

protocol MoreViewModelLifeCycle: AnyObject {
    func load()
    func refreshFeedingsIndicator()
}

@MainActor
protocol MoreViewInteraction: AnyObject {
    func handleActionEvent(_ event: MoreViewActionEvent)
}

protocol MoreViewState: AnyObject {
    var onSectionsHaveBeenPrepared: (([MoreSectionView]) -> Void)? { get set }
    var onLogoutVisibilityHaveBeenPrepared: ((Bool) -> Void)? { get set }
}

// MARK: - Model

// sourcery: AutoMockable
protocol MoreModelProtocol: AnyObject {
    func fetchSections() -> [MoreSectionModel]
    func hasUnseenPendingFeedings() async throws -> Bool
}

// MARK: - Coordinator
@MainActor
protocol MoreCoordinatable: Coordinatable {
    func routeTo(_ route: MoreRoute)
}

// MARK: - Enums
enum MoreRoute {
    case account
    case feedings
    case faq
    case donate
    case about
    case alert
    case termsAndConditions
    case privacyPolicy
    case qaMenu
    case logout
    case error(String)

    init?(rawValue: String) {
        switch rawValue {
        case MoreActionType.feedings.rawValue:
            self = .feedings
        case MoreActionType.faq.rawValue:
            self = .faq
        case MoreActionType.donate.rawValue:
            self = .donate
        case MoreActionType.about.rawValue:
            self = .about
        case MoreActionType.termsAndConditions.rawValue:
            self = .termsAndConditions
        case MoreActionType.privacyPolicy.rawValue:
            self = .privacyPolicy
        case MoreActionType.account.rawValue:
            self = .account
        case MoreActionType.qaMenu.rawValue:
            self = .qaMenu
        default:
            return nil
        }
    }
}

enum MoreViewActionEvent {
    case tapInside(_ identifier: String)
    case logout
}
