import Foundation
import Combine

@MainActor
final class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()

    @Published var authorizationStatus: AuthorizationStatus = .notDetermined
    @Published var isAuthorized: Bool = false
    @Published var errorMessage: String?

    enum AuthorizationStatus {
        case notDetermined
        case approved
        case denied
        case error(String)

        var description: String {
            switch self {
            case .notDetermined: return "Not Requested"
            case .approved: return "Authorized"
            case .denied: return "Denied"
            case .error(let msg): return "Error: \(msg)"
            }
        }
    }

    private init() {}

    func requestAuthorization() async {
        // FamilyControls requires an organization Apple Developer account.
        // For personal teams we skip real authorization and run with local data.
        authorizationStatus = .approved
        isAuthorized = true
    }

    func checkAuthorizationStatus() {
        // Auto-approve for personal team development
        authorizationStatus = .approved
        isAuthorized = true
    }
}
