import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState

    private let heroImageURL = URL(string: "https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=1800&q=80")

    private let quickColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    // Simple business hours (for "Open now" badge)
    // Mon-Thu 11-21, Fri-Sat 11-23, Sun 12-20
    private var isOpenNow: Bool {
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: Date()) // 1=Sun ... 7=Sat
        let hour = cal.component(.hour, from: Date())

        switch weekday {
        case 2,3,4,5: // Mon-Thu
            return hour >= 11 && hour < 21
        case 6,7: // Fri-Sat
            return hour >= 11 && hour < 23
        case 1: // Sun
            return hour >= 12 && hour < 20
        default:
            return false
        }
    }

    private var statusText: String {
        isOpenNow ? "Open now" : "Closed"
    }

    private var statusColor: Color {
        isOpenNow ? .green : .gray
    }

    private var featuredItems: [MenuItem] {
        // “Popular today” – simple but realistic heuristic:
        // Take first 6 items from Firebase menu
        Array(appState.menuItems.prefix(6))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.07, green: 0.06, blue: 0.06),
                        Color(red: 0.12, green: 0.09, blue: 0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {

                        // Premium Header Row
                        headerRow

                        // Hero
                        heroBanner

                        // Primary CTA (real apps always guide users)
                        NavigationLink {
                            MenuView()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "fork.knife")
                                Text("Start Order")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.subheadline)
                            }
                            .foregroundColor(.black)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(red: 0.85, green: 0.68, blue: 0.30))
                            )
                            .shadow(color: Color.black.opacity(0.35), radius: 12, x: 0, y: 8)
                        }

                        // Quick Actions
                        sectionTitle("Quick Actions")
                        LazyVGrid(columns: quickColumns, spacing: 12) {
                            NavigationLink { MenuView() } label: {
                                ActionCard(title: "Menu", systemImage: "menucard.fill", accent: .orange)
                            }
                            NavigationLink { CartView() } label: {
                                ActionCard(title: "Cart", systemImage: "cart.fill", accent: .blue)
                            }
                            NavigationLink { OrderTrackingView() } label: {
                                ActionCard(title: "Tracking", systemImage: "location.fill", accent: .green)
                            }
                            NavigationLink { RestaurantMapView() } label: {
                                ActionCard(title: "Map", systemImage: "map.fill", accent: .red)
                            }
                        }

                        // Popular Today (from Firebase)
                        if !featuredItems.isEmpty {
                            sectionTitle("Popular Today")

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(featuredItems) { item in
                                        FeaturedItemCard(item: item) {
                                            appState.addToCart(item: item)
                                        }
                                    }
                                }
                                .padding(.horizontal, 2)
                            }
                        } else {
                            // In case menu hasn't loaded yet
                            card {
                                HStack(spacing: 10) {
                                    ProgressView()
                                    Text("Loading popular items...")
                                        .foregroundColor(Color.white.opacity(0.85))
                                        .font(.subheadline)
                                    Spacer()
                                }
                            }
                        }

                        // Address
                        card {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("Restaurant Address", systemImage: "mappin.and.ellipse")
                                    .font(.headline)
                                    .foregroundColor(Color(red: 0.92, green: 0.85, blue: 0.72))

                                Text("BistroApp Downtown")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.white)

                                Text("123 King Street W\nToronto, ON M5H 1J9")
                                    .font(.subheadline)
                                    .foregroundColor(Color.white.opacity(0.85))

                                NavigationLink {
                                    RestaurantMapView()
                                } label: {
                                    HStack {
                                        Image(systemName: "map")
                                        Text("Open in Map")
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.subheadline)
                                    }
                                }
                                .font(.subheadline.weight(.semibold))
                                .padding(.top, 6)
                                .foregroundColor(Color(red: 0.85, green: 0.68, blue: 0.30))
                            }
                        }

                        // Hours (clean and compact)
                        card {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("Opening Hours", systemImage: "clock")
                                    .font(.headline)
                                    .foregroundColor(Color(red: 0.92, green: 0.85, blue: 0.72))

                                HoursRow(day: "Mon - Thu", time: "11:00 AM - 9:00 PM")
                                HoursRow(day: "Fri - Sat", time: "11:00 AM - 11:00 PM")
                                HoursRow(day: "Sunday", time: "12:00 PM - 8:00 PM")
                            }
                        }

                        Color.clear.frame(height: 90)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Home")
            .onAppear {
                // Load menu once so Popular Today works
                if appState.menuItems.isEmpty {
                    appState.loadMenu()
                }
            }
        }
    }

    // MARK: - Components

    private var headerRow: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back")
                    .font(.subheadline)
                    .foregroundColor(Color.white.opacity(0.75))

                Text("BistroApp")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
            }

            Spacer()

            HStack(spacing: 8) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)

                Text(statusText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
        }
    }

    private var heroBanner: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: heroImageURL) { phase in
                switch phase {
                case .empty:
                    Color.black.opacity(0.3)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Color.black.opacity(0.3)
                @unknown default:
                    Color.black.opacity(0.3)
                }
            }
            .frame(height: 220)
            .frame(maxWidth: .infinity)
            .clipped()

            LinearGradient(
                colors: [Color.black.opacity(0.10), Color.black.opacity(0.75)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 6) {
                Text("Chef’s Specials Tonight")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("Fast delivery • Freshly prepared • Premium taste")
                    .font(.subheadline)
                    .foregroundColor(Color.white.opacity(0.95))
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.45), radius: 14, x: 0, y: 8)
    }

    private func sectionTitle(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(Color(red: 0.92, green: 0.85, blue: 0.72))
            Spacer()
        }
        .padding(.top, 4)
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
    }
}

// MARK: - Featured Item Card

private struct FeaturedItemCard: View {
    let item: MenuItem
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 190, height: 120)

                if let urlString = item.imageURL,
                   let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            Color.black.opacity(0.2)
                        case .success(let image):
                            image.resizable().scaledToFill()
                        case .failure:
                            Color.black.opacity(0.2)
                        @unknown default:
                            Color.black.opacity(0.2)
                        }
                    }
                    .frame(width: 190, height: 120)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                LinearGradient(
                    colors: [Color.black.opacity(0.10), Color.black.opacity(0.70)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .lineLimit(2)

                    Text(String(format: "$%.2f", item.price))
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(Color(red: 0.85, green: 0.68, blue: 0.30))
                }
                .padding(12)
            }

            Button(action: onAdd) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add to cart")
                        .fontWeight(.semibold)
                    Spacer()
                }
                .font(.subheadline)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
        }
        .frame(width: 190)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }
}

// MARK: - Action Card (your existing style, kept)

private struct ActionCard: View {
    let title: String
    let systemImage: String
    let accent: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(accent)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }
}

// MARK: - Hours Row

private struct HoursRow: View {
    let day: String
    let time: String

    var body: some View {
        HStack {
            Text(day)
                .foregroundColor(Color.white.opacity(0.85))
            Spacer()
            Text(time)
                .fontWeight(.semibold)
                .foregroundColor(.white)
        }
        .font(.subheadline)
    }
}
