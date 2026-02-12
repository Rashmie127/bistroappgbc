import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        Group {
            if authService.user == nil {
                LoginView()
            } else {
                TabView {
                    NavigationStack { HomeView() }
                        .tabItem { Label("Home", systemImage: "house") }

                    NavigationStack { MenuView() }
                        .tabItem { Label("Menu", systemImage: "menucard") }

                    NavigationStack { CartView() }
                        .tabItem { Label("Cart", systemImage: "cart") }

                    NavigationStack { OrderTrackingView() }
                        .tabItem { Label("Tracking", systemImage: "location") }

                    NavigationStack { ProfileView() }
                        .tabItem { Label("Profile", systemImage: "person") }
                }
            }
        }
    }
}
