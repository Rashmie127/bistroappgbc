import SwiftUI

struct MenuView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                // Premium soft background
                LinearGradient(
                    colors: [
                        Color(.systemGroupedBackground),
                        Color(.secondarySystemGroupedBackground)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                List {
                    ForEach(appState.menuItems) { item in
                        let qty = appState.cartQuantity(for: item)
                        MenuItemCard(
                            item: item,
                            isAdded: qty > 0,
                            quantity: qty
                        ) {
                            appState.addToCart(item: item)
                        }
                        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Menu")
            .overlay {
                if appState.menuItems.isEmpty {
                    PremiumEmptyState(
                        icon: "tray",
                        title: "No Menu Items Yet",
                        subtitle: "Your menu will load from Firebase."
                    )
                }
            }
        }
    }
}

// MARK: - Premium Menu Card

private struct MenuItemCard: View {
    let item: MenuItem
    let isAdded: Bool
    let quantity: Int
    let onAdd: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            MenuItemImage(urlString: item.imageURL)
                .frame(width: 84, height: 84)
                .clipped()

            VStack(alignment: .leading, spacing: 6) {
                Text(item.name)
                    .font(.headline)
                    .lineLimit(2)

                Text(item.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(String(format: "$%.2f", item.price))
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    Spacer()

                    Button(action: onAdd) {
                        HStack(spacing: 6) {
                            Image(systemName: isAdded ? "checkmark.circle.fill" : "plus.circle.fill")
                            Text(isAdded ? "Added" : "Add")
                            if isAdded && quantity > 1 {
                                Text("x\(quantity)")
                                    .fontWeight(.regular)
                            }
                        }
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isAdded ? .green : .blue)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .contentShape(Rectangle())
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
        )
    }
}


// MARK: - Image Loader

private struct MenuItemImage: View {
    let urlString: String?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.gray.opacity(0.12))

            if let urlString,
               let url = URL(string: urlString) {

                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Image(systemName: "photo")
                            .font(.title2)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            } else {
                Image(systemName: "photo")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
        .clipped()
    }
}

// MARK: - Premium Empty State

private struct PremiumEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundColor(.gray)

            Text(title)
                .font(.headline)

            Text(subtitle)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}
