import SwiftUI

struct OrderTrackingView: View {
    @EnvironmentObject var appState: AppState

    @State private var dishRatings: [String: Int] = [:]
    @State private var driverRatings: [String: Int] = [:]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(.systemGroupedBackground), Color(.secondarySystemGroupedBackground)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                List {
                    if appState.orders.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: 44))
                                .foregroundColor(.gray)

                            Text("No orders yet")
                                .font(.headline)

                            Text("Place an order from the Cart to see tracking here.")
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(appState.orders) { order in
                            VStack(alignment: .leading, spacing: 12) {

                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Order")
                                            .font(.headline)

                                        if let date = order.createdAt {
                                            Text(date.formatted(date: .abbreviated, time: .shortened))
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                        } else {
                                            Text("Just now")
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                        }
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 6) {
                                        statusBadge(order.status)
                                        Text(String(format: "$%.2f", order.totalPrice))
                                            .font(.headline)
                                    }
                                }

                                if isDelivered(order.status) {
                                    ratingCard(order: order)
                                } else {
                                    deliveryDetailsCard(order: order)
                                }

                                Divider()

                                ForEach(order.items) { item in
                                    HStack {
                                        Text(item.name)
                                            .font(.subheadline)

                                        Spacer()

                                        Text("x\(item.quantity)")
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
                            )
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .refreshable {
                    appState.loadOrders()
                }
            }
            .navigationTitle("Tracking")
            .toolbar {
                Button("Refresh") {
                    appState.loadOrders()
                }
            }
            .onAppear {
                appState.loadOrders()
            }
        }
    }

    private func isDelivered(_ status: String) -> Bool {
        status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "delivered"
    }

    @ViewBuilder
    private func deliveryDetailsCard(order: Order) -> some View {
        let driver = (order.driverName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
        ? order.driverName!
        : "Assigning driver..."

        let etaTimeText: String = {
            if let eta = order.estimatedDeliveryAt {
                return eta.formatted(date: .omitted, time: .shortened)
            } else {
                return "Calculating..."
            }
        }()

        let remainingMinutes: Int? = {
            guard let eta = order.estimatedDeliveryAt else { return nil }
            return Int(eta.timeIntervalSinceNow / 60)
        }()

        let etaLineText: String = {
            guard let remainingMinutes else {
                return etaTimeText
            }
            if remainingMinutes <= 0 {
                return "\(etaTimeText) • Arriving soon"
            } else {
                return "\(etaTimeText) • ~\(remainingMinutes) min"
            }
        }()

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "bicycle")
                    .foregroundStyle(.secondary)
                Text("Delivery Details")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
            }

            HStack(alignment: .top, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "person.fill")
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Driver")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(driver)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }

                Spacer()

                HStack(spacing: 8) {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ETA")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(etaLineText)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    @ViewBuilder
    private func ratingCard(order: Order) -> some View {
        let dishValue = dishRatings[order.id] ?? 0
        let driverValue = driverRatings[order.id] ?? 0

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
                Text("Delivered — Rate Your Experience")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
            }

            HStack {
                Text("Rate the dish")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                StarRating(rating: Binding(
                    get: { dishValue },
                    set: { dishRatings[order.id] = $0 }
                ))
            }

            HStack {
                Text("Rate the driver")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                StarRating(rating: Binding(
                    get: { driverValue },
                    set: { driverRatings[order.id] = $0 }
                ))
            }

            Text("Thank you for your feedback!")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    @ViewBuilder
    private func statusBadge(_ status: String) -> some View {
        let normalized = status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let (text, icon, color): (String, String, Color) = {
            switch normalized {
            case "placed":
                return ("Placed", "checkmark.circle.fill", .gray)
            case "preparing":
                return ("Preparing", "flame.fill", .orange)
            case "ready":
                return ("Ready", "bag.fill", .blue)
            case "out for delivery":
                return ("Out for Delivery", "bicycle.circle.fill", .purple)
            case "delivered":
                return ("Delivered", "truck.box.fill", .green)
            default:
                return (status, "info.circle.fill", .gray)
            }
        }()

        HStack(spacing: 6) {
            Image(systemName: icon)
            Text(text)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .foregroundColor(.white)
        .background(color)
        .clipShape(Capsule())
    }
}

private struct StarRating: View {
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .foregroundStyle(star <= rating ? Color.yellow : Color.gray.opacity(0.6))
                    .onTapGesture { rating = star }
            }
        }
    }
}
