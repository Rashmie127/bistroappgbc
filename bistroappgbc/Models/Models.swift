import Foundation

// MARK: - Menu Item Model
struct MenuItem: Identifiable, Codable {
    var id: String
    var name: String
    var description: String
    var price: Double
    var category: String
    var imageURL: String?
}

// MARK: - Cart Item Model
struct CartItem: Identifiable, Codable {
    var id: String
    var menuItem: MenuItem
    var quantity: Int
}

// MARK: - Order Item Model (stored inside Firestore "orders" documents)
struct OrderItem: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var price: Double
    var quantity: Int
}

// MARK: - Order Model (for Tracking)
struct Order: Identifiable, Codable {
    var id: String
    var items: [OrderItem]
    var totalPrice: Double
    var status: String
    var createdAt: Date?

    // Customer details
    var customerName: String?
    var address: String?
    var phone: String?
    var allergyInfo: String?

    // ✅ New tracking details
    var driverName: String?
    var estimatedDeliveryAt: Date?
}
