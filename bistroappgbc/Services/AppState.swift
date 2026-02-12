import Foundation
import SwiftUI

@MainActor
final class AppState: ObservableObject {

    private let firebaseService = FirebaseService()

    @Published var menuItems: [MenuItem] = []
    @Published var cartItems: [CartItem] = []
    @Published var orders: [Order] = []

    // MARK: - Firestore

    func loadMenu() {
        Task {
            do {
                let items = try await firebaseService.fetchMenuItems()
                self.menuItems = items
            } catch {
                print("❌ Firestore fetchMenuItems error: \(error)")
            }
        }
    }

    func loadOrders() {
        Task {
            do {
                let fetched = try await firebaseService.fetchOrders()
                self.orders = fetched
            } catch {
                print("❌ Firestore fetchOrders error: \(error)")
            }
        }
    }

    // MARK: - Checkout / Order

    func checkout(customerName: String, address: String, phone: String, allergyInfo: String) {
        guard !cartItems.isEmpty else { return }

        let total = cartTotal()
        let allergyValue: String? = allergyInfo.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : allergyInfo

        Task {
            do {
                // ✅ Create order and capture the orderId (needed for auto updates)
                let orderId = try await firebaseService.createOrder(
                    cartItems: cartItems,
                    totalPrice: total,
                    customerName: customerName,
                    address: address,
                    phone: phone,
                    allergyInfo: allergyValue
                )

                clearCart()
                loadOrders()

                print("✅ Order successfully created: \(orderId)")

                // ✅ Automatically update status on your timeline
                startAutoStatusUpdates(orderId: orderId)

            } catch {
                print("❌ Error creating order: \(error)")
            }
        }
    }

    // MARK: - Auto Status Updates ✅

    private func startAutoStatusUpdates(orderId: String) {
        let service = firebaseService

        // After 30 sec → Preparing
        Task.detached {
            do {
                try await Task.sleep(nanoseconds: 30 * 1_000_000_000)
                try await service.updateOrderStatus(orderId: orderId, newStatus: "Preparing")
            } catch {
                print("❌ Auto update to Preparing failed: \(error)")
            }
        }

        // After 10 min → Out for Delivery
        Task.detached {
            do {
                try await Task.sleep(nanoseconds: 10 * 60 * 1_000_000_000)
                try await service.updateOrderStatus(orderId: orderId, newStatus: "Out for Delivery")
            } catch {
                print("❌ Auto update to Out for Delivery failed: \(error)")
            }
        }

        // After 15 min → Delivered
        Task.detached {
            do {
                try await Task.sleep(nanoseconds: 15 * 60 * 1_000_000_000)
                try await service.updateOrderStatus(orderId: orderId, newStatus: "Delivered")
            } catch {
                print("❌ Auto update to Delivered failed: \(error)")
            }
        }

        // Refresh a bit after placing order so UI stays current
        Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(nanoseconds: 2 * 1_000_000_000)
            self.loadOrders()
        }
    }

    // MARK: - Cart Helpers

    func addToCart(item: MenuItem, quantity: Int = 1) {
        if let index = cartItems.firstIndex(where: { $0.menuItem.id == item.id }) {
            cartItems[index].quantity += quantity
        } else {
            let cartItem = CartItem(id: UUID().uuidString, menuItem: item, quantity: quantity)
            cartItems.append(cartItem)
        }
    }

    func removeFromCart(cartItem: CartItem) {
        cartItems.removeAll { $0.id == cartItem.id }
    }

    func updateQuantity(cartItem: CartItem, quantity: Int) {
        guard let index = cartItems.firstIndex(where: { $0.id == cartItem.id }) else { return }
        cartItems[index].quantity = max(1, quantity)
    }

    func clearCart() {
        cartItems.removeAll()
    }

    func cartTotal() -> Double {
        cartItems.reduce(0) { total, item in
            total + (item.menuItem.price * Double(item.quantity))
        }
    }

    // ✅ Used by MenuView for “Added”
    func cartQuantity(for item: MenuItem) -> Int {
        cartItems.first(where: { $0.menuItem.id == item.id })?.quantity ?? 0
    }
}
