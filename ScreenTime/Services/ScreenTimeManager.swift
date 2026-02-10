import Foundation
import FamilyControls
import DeviceActivity
import SwiftData
import Combine

@MainActor
final class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()

    @Published var authorizationStatus: AuthorizationStatus = .notDetermined
    @Published var isAuthorized: Bool = false
    @Published var errorMessage: String?

    private let center = AuthorizationCenter.shared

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
        do {
            try await center.requestAuthorization(for: .individual)
            authorizationStatus = .approved
            isAuthorized = true
        } catch {
            authorizationStatus = .error(error.localizedDescription)
            isAuthorized = false
            errorMessage = error.localizedDescription
        }
    }

    func checkAuthorizationStatus() {
        switch center.authorizationStatus {
        case .approved:
            authorizationStatus = .approved
            isAuthorized = true
        case .denied:
            authorizationStatus = .denied
            isAuthorized = false
        case .notDetermined:
            authorizationStatus = .notDetermined
            isAuthorized = false
        @unknown default:
            authorizationStatus = .notDetermined
            isAuthorized = false
        }
    }
}
