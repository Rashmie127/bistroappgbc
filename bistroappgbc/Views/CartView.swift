import SwiftUI

struct CartView: View {
    @EnvironmentObject var appState: AppState

    // Customer details
    @State private var customerName = ""

    // Professional address fields
    @State private var streetAddress = ""
    @State private var unitNumber = ""
    @State private var city = ""
    @State private var province = ""
    @State private var postalCode = ""

    @State private var phone = ""
    @State private var allergyInfo = ""

    // Navigation
    @State private var goToPayment = false

    private var totalText: String {
        String(format: "$%.2f", appState.cartTotal())
    }

    private var canContinueToPayment: Bool {
        !appState.cartItems.isEmpty &&
        !customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !streetAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !province.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !postalCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !phone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var fullAddress: String {
        let trimmedUnit = unitNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let unitPart = trimmedUnit.isEmpty ? "" : ", Unit \(trimmedUnit)"
        return "\(streetAddress), \(city), \(province) \(postalCode)\(unitPart)"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundView

                if appState.cartItems.isEmpty {
                    EmptyCartView()
                } else {
                    cartList
                }
            }
            .navigationTitle("Cart")
            .navigationDestination(isPresented: $goToPayment) {
                PaymentView(
                    customerName: customerName,
                    address: fullAddress,
                    phone: phone,
                    allergyInfo: allergyInfo,
                    onPaymentSuccess: {
                        // ✅ Clear form ONLY after successful payment
                        resetCustomerForm()
                    }
                )
                .environmentObject(appState)
            }
            .onChange(of: appState.cartItems.count) { newCount in
                // ✅ Extra safety: if cart becomes empty, clear fields
                if newCount == 0 {
                    resetCustomerForm()
                }
            }
        }
    }

    // MARK: - Background
    private var backgroundView: some View {
        LinearGradient(
            colors: [Color(.systemGroupedBackground), Color(.secondarySystemGroupedBackground)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // MARK: - Cart List
    private var cartList: some View {
        List {
            Section("Your Items") {
                ForEach(appState.cartItems) { cartItem in
                    CartItemRow(
                        cartItem: cartItem,
                        onUpdateQuantity: { newQty in
                            appState.updateQuantity(cartItem: cartItem, quantity: newQty)
                        }
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
                .onDelete(perform: deleteItems)
            }

            Section {
                TextField("Full Name", text: $customerName)
                    .textInputAutocapitalization(.words)

                TextField("Street Address", text: $streetAddress)
                    .textInputAutocapitalization(.words)

                TextField("Apartment / Unit (optional)", text: $unitNumber)
                    .textInputAutocapitalization(.words)

                TextField("City", text: $city)
                    .textInputAutocapitalization(.words)

                TextField("Province (e.g., ON)", text: $province)
                    .textInputAutocapitalization(.characters)
                    .onChange(of: province) { newValue in
                        let lettersOnly = newValue.uppercased().filter { $0.isLetter }
                        let formatted = String(lettersOnly.prefix(2))
                        if province != formatted {
                            province = formatted
                        }
                    }

                TextField("Postal Code (e.g., M5H 1J9)", text: $postalCode)
                    .textInputAutocapitalization(.characters)
                    .onChange(of: postalCode) { newValue in
                        let cleaned = newValue.uppercased().filter { $0.isLetter || $0.isNumber }
                        var result = ""
                        for (i, ch) in cleaned.enumerated() {
                            if i == 3 { result.append(" ") }
                            if i >= 6 { break }
                            result.append(ch)
                        }
                        if postalCode != result {
                            postalCode = result
                        }
                    }

                TextField("Phone Number", text: $phone)
                    .keyboardType(.phonePad)
                    .onChange(of: phone) { newValue in
                        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                        var result = ""

                        for (i, ch) in trimmed.enumerated() {
                            if i == 0 && ch == "+" {
                                result.append(ch)
                                continue
                            }
                            if ch.isNumber {
                                result.append(ch)
                            }
                        }

                        let limited: String
                        if result.hasPrefix("+") {
                            limited = String(result.prefix(16))
                        } else {
                            limited = String(result.prefix(15))
                        }

                        if phone != limited {
                            phone = limited
                        }
                    }

                TextField("Allergy Info (optional)", text: $allergyInfo)
            } header: {
                Text("Customer Details")
            } footer: {
                Text("Please provide accurate contact info for delivery updates.")
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .safeAreaInset(edge: .bottom) {
            continueBar
        }
    }

    // MARK: - Continue Bar
    private var continueBar: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Total").font(.headline)
                Spacer()
                Text(totalText).font(.headline).fontWeight(.bold)
            }

            Button {
                goToPayment = true
            } label: {
                Text("Continue to Payment")
            }
            .buttonStyle(.borderedProminent)
            .disabled(!canContinueToPayment)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.10), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    // MARK: - Actions
    private func deleteItems(_ indexSet: IndexSet) {
        for index in indexSet {
            let item = appState.cartItems[index]
            appState.removeFromCart(cartItem: item)
        }
    }

    private func resetCustomerForm() {
        customerName = ""
        streetAddress = ""
        unitNumber = ""
        city = ""
        province = ""
        postalCode = ""
        phone = ""
        allergyInfo = ""
    }
}

// MARK: - Smaller Views

private struct CartItemRow: View {
    let cartItem: CartItem
    let onUpdateQuantity: (Int) -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(cartItem.menuItem.name)
                    .font(.headline)

                Text(String(format: "$%.2f", cartItem.menuItem.price))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Stepper(value: Binding(
                get: { cartItem.quantity },
                set: { onUpdateQuantity($0) }
            ), in: 1...20) {
                Text("\(cartItem.quantity)")
                    .frame(width: 24, alignment: .trailing)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
        )
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }
}

private struct EmptyCartView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "cart.fill")
                .font(.system(size: 44))
                .foregroundColor(.gray)

            Text("Your cart is empty")
                .font(.headline)

            Text("Add items from the Menu tab.")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
        )
        .padding()
    }
}
