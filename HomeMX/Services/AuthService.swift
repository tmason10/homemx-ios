import Foundation
import Security

enum UserRole: String, Codable {
    case member, technician, admin
}

struct AppUser: Codable {
    let id: UUID
    let email: String
    let role: UserRole
    let firstName: String?
    let lastName: String?
}

@MainActor
final class AuthService: ObservableObject {
    @Published var currentUser: AppUser?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var testModeRole: UserRole? = nil

    var userRole: UserRole {
        currentUser?.role ?? .member
    }

    private let api: APIClient
    private let keychain = KeychainHelper.shared

    init(api: APIClient = .shared) {
        self.api = api
        Task { await restoreSession() }
    }

    // Members: Magic link (no password)
    func requestMagicLink(email: String) async throws {
        isLoading = true
        defer { isLoading = false }

        struct MagicLinkRequest: Encodable { let email: String }
        let _: EmptyResponse = try await api.post(
            "/auth/magic-link",
            body: MagicLinkRequest(email: email)
        )
    }

    func verifyToken(_ token: String) async throws {
        isLoading = true
        defer { isLoading = false }

        struct VerifyRequest: Encodable { let token: String }
        struct AuthResponse: Decodable {
            let accessToken: String
            let user: AppUser
        }

        let response: AuthResponse = try await api.post(
            "/auth/verify",
            body: VerifyRequest(token: token)
        )

        await api.setToken(response.accessToken)
        keychain.save(response.accessToken, forKey: "auth_token")
        keychain.save(try JSONEncoder().encode(response.user), forKey: "user_data")

        currentUser = response.user
        isAuthenticated = true
    }

    // Technicians: email/password (offline-capable)
    func loginWithPassword(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }

        struct LoginRequest: Encodable { let email: String; let password: String }
        struct AuthResponse: Decodable {
            let accessToken: String
            let user: AppUser
        }

        let response: AuthResponse = try await api.post(
            "/auth/login",
            body: LoginRequest(email: email, password: password)
        )

        await api.setToken(response.accessToken)
        keychain.save(response.accessToken, forKey: "auth_token")
        keychain.save(try JSONEncoder().encode(response.user), forKey: "user_data")

        currentUser = response.user
        isAuthenticated = true
    }

    func restoreSession() async {
        guard let token = keychain.loadString(forKey: "auth_token"),
              let userData = keychain.loadData(forKey: "user_data"),
              let user = try? JSONDecoder().decode(AppUser.self, from: userData) else {
            return
        }

        await api.setToken(token)
        currentUser = user
        isAuthenticated = true
    }

    func signOut() {
        currentUser = nil
        isAuthenticated = false
        testModeRole = nil
    }

    // Demo mode: load mock user for development
    func loadDemoMember() {
        currentUser = AppUser(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            email: "sarah.mitchell@email.com",
            role: .member,
            firstName: "Sarah",
            lastName: "Mitchell"
        )
        isAuthenticated = true
        testModeRole = .member
    }

    func loadDemoTech() {
        currentUser = AppUser(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            email: "robert.chen@homemx.com",
            role: .technician,
            firstName: "Robert",
            lastName: "Chen"
        )
        isAuthenticated = true
        testModeRole = .technician
    }

    func loadDemoGuest() {
        currentUser = nil
        isAuthenticated = false
        testModeRole = nil
    }

    /// Cycles: Guest -> Member (Sarah Mitchell) -> Tech (Robert Chen) -> Guest
    func cycleTestRole() {
        switch testModeRole {
        case nil:
            // Currently guest -> go to member
            loadDemoMember()
        case .member:
            // Currently member -> go to tech
            loadDemoTech()
        case .technician, .admin:
            // Currently tech/admin -> go to guest
            loadDemoGuest()
        }
    }

    var testModeLabel: String {
        switch testModeRole {
        case nil: return "Guest"
        case .member: return "Member"
        case .technician: return "Tech"
        case .admin: return "Admin"
        }
    }
}

private struct EmptyResponse: Decodable {}
