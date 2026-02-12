import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authService: AuthService

    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("BistroApp")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text(isSignUp ? "Create your account" : "Sign in to continue")
                    .foregroundStyle(.secondary)

                TextField("Email", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .textFieldStyle(.roundedBorder)

                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)

                if let msg = authService.authErrorMessage {
                    Text(msg)
                        .foregroundColor(.red)
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                }

                Button {
                    if isSignUp {
                        authService.signUp(email: email, password: password)
                    } else {
                        authService.signIn(email: email, password: password)
                    }
                } label: {
                    if authService.isLoading {
                        HStack {
                            ProgressView()
                            Text("Please wait...")
                        }
                    } else {
                        Text(isSignUp ? "Sign Up" : "Sign In")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(authService.isLoading || email.isEmpty || password.isEmpty)

                Button {
                    isSignUp.toggle()
                    authService.authErrorMessage = nil
                } label: {
                    Text(isSignUp ? "Already have an account? Sign In" : "New here? Create an account")
                        .font(.footnote)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Account")
        }
    }
}
