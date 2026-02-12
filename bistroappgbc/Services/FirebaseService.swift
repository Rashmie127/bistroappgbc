import Foundation
import FirebaseFirestore

struct FirebaseService {

    private let db = Firestore.firestore()

    // MARK: - Fetch Menu
    func fetchMenuItems() async throws -> [MenuItem] {
        let snapshot = try await db.collection("menu").getDocuments()

        let items: [MenuItem] = snapshot.documents.compactMap { doc in
            let data = doc.data()

            let name = data["name"] as? String ?? ""
            let description = data["description"] as? String ?? ""
            let category = data["category"] as? String ?? ""
            let imageURL = data["imageURL"] as? String

            let priceDouble: Double
            if let p = data["price"] as? Double {
                priceDouble = p
            } else if let p = data["price"] as? Int {
                priceDouble = Double(p)
            } else {
                priceDouble = 0.0
            }

            return MenuItem(
                id: doc.documentID,
                name: name,
                description: description,
                price: priceDouble,
                category: category,
                imageURL: imageURL
            )
        }

        return items
    }

    // MARK: - Create Order (returns orderId ✅)
    func createOrder(
        cartItems: [CartItem],
        totalPrice: Double,
        customerName: String,
        address: String,
        phone: String,
        allergyInfo: String?
    ) async throws -> String {

        let orderItems: [[String: Any]] = cartItems.map { cartItem in
            [
                "menuItemId": cartItem.menuItem.id,
                "name": cartItem.menuItem.name,
                "price": cartItem.menuItem.price,
                "quantity": cartItem.quantity
            ]
        }

        // ✅ Simulated assignment-friendly delivery info
        let driverNames = ["Aman", "Priya", "Jason", "Emily", "Noah", "Olivia", "Ravi", "Sophia"]
        let driver = driverNames.randomElement() ?? "Assigned soon"

        // ✅ Match your timeline: Delivered after 15 minutes
        let etaDate = Date().addingTimeInterval(15 * 60)

        var orderData: [String: Any] = [
            "items": orderItems,
            "totalPrice": totalPrice,
            "status": "Placed",
            "createdAt": FieldValue.serverTimestamp(),

            // Customer info
            "customerName": customerName,
            "address": address,
            "phone": phone,

            // Tracking details
            "driverName": driver,
            "estimatedDeliveryAt": Timestamp(date: etaDate)
        ]

        if let allergyInfo {
            orderData["allergyInfo"] = allergyInfo
        }

        let ref = try await db.collection("orders").addDocument(data: orderData)
        return ref.documentID
    }

    // MARK: - Fetch Orders (for Tracking)
    func fetchOrders() async throws -> [Order] {
        let snapshot = try await db.collection("orders")
            .order(by: "createdAt", descending: true)
            .getDocuments()

        let orders: [Order] = snapshot.documents.compactMap { doc in
            let data = doc.data()

            let totalPrice: Double
            if let t = data["totalPrice"] as? Double {
                totalPrice = t
            } else if let t = data["totalPrice"] as? Int {
                totalPrice = Double(t)
            } else {
                totalPrice = 0.0
            }

            let status = data["status"] as? String ?? "Placed"

            var createdAt: Date? = nil
            if let ts = data["createdAt"] as? Timestamp {
                createdAt = ts.dateValue()
            }

            // ETA
            var eta: Date? = nil
            if let ts = data["estimatedDeliveryAt"] as? Timestamp {
                eta = ts.dateValue()
            }

            let rawItems = data["items"] as? [[String: Any]] ?? []
            let items: [OrderItem] = rawItems.map { dict in
                let name = dict["name"] as? String ?? "Item"
                let quantity = dict["quantity"] as? Int ?? 1

                let price: Double
                if let p = dict["price"] as? Double {
                    price = p
                } else if let p = dict["price"] as? Int {
                    price = Double(p)
                } else {
                    price = 0.0
                }

                return OrderItem(name: name, price: price, quantity: quantity)
            }

            return Order(
                id: doc.documentID,
                items: items,
                totalPrice: totalPrice,
                status: status,
                createdAt: createdAt,

                customerName: data["customerName"] as? String,
                address: data["address"] as? String,
                phone: data["phone"] as? String,
                allergyInfo: data["allergyInfo"] as? String,

                driverName: data["driverName"] as? String,
                estimatedDeliveryAt: eta
            )
        }

        return orders
    }

    // MARK: - Update Order Status ✅
    func updateOrderStatus(orderId: String, newStatus: String) async throws {
        try await db.collection("orders")
            .document(orderId)
            .updateData([
                "status": newStatus
            ])
    }
}
