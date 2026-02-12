import Foundation
import FirebaseAuth

@MainActor
final class AuthService: ObservableObject {

    @Published var user: User? = nil
    @Published var isLoading: Bool = false
    @Published var authErrorMessage: String? = nil

    // ✅ Add this (so ProfileView can show the signed-in email)
    var userEmail: String? {
        user?.email
    }

    // ✅ Store listener to avoid the "unused result" warning
    private var authListenerHandle: AuthStateDidChangeListenerHandle?

    init() {
        self.user = Auth.auth().currentUser

        authListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self else { return }
            self.user = user
        }
    }

    deinit {
        if let handle = authListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    func signUp(email: String, password: String) {
        authErrorMessage = nil
        isLoading = true

        Task {
            do {
                _ = try await Auth.auth().createUser(withEmail: email, password: password)
            } catch {
                authErrorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func signIn(email: String, password: String) {
        authErrorMessage = nil
        isLoading = true

        Task {
            do {
                _ = try await Auth.auth().signIn(withEmail: email, password: password)
            } catch {
                authErrorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func signOut() {
        authErrorMessage = nil
        do {
            try Auth.auth().signOut()
        } catch {
            authErrorMessage = error.localizedDescription
        }
    }
}
