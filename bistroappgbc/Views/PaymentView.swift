import SwiftUI

enum PaymentMethod: String, CaseIterable, Identifiable {
    case card = "Card"
    case applePay = "Apple Pay"

    var id: String { rawValue }
}

struct PaymentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let customerName: String
    let address: String
    let phone: String
    let allergyInfo: String
    let onPaymentSuccess: () -> Void

    @State private var method: PaymentMethod = .card
    @State private var isPaying = false
    @State private var showSuccess = false

    // Card fields (UI only; not real processing)
    @State private var cardName = ""
    @State private var cardNumber = ""
    @State private var expiry = ""
    @State private var cvv = ""

    private var totalText: String {
        String(format: "$%.2f", appState.cartTotal())
    }

    private var cardDigits: String {
        cardNumber.filter { $0.isNumber }
    }

    private var cvvDigits: String {
        cvv.filter { $0.isNumber }
    }

    private var expiryClean: String {
        expiry.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var expiryOk: Bool {
        // Must be MM/YY, month 01-12
        let parts = expiryClean.split(separator: "/")
        guard parts.count == 2,
              parts[0].count == 2,
              parts[1].count == 2,
              let mm = Int(parts[0]),
              (1...12).contains(mm)
        else { return false }
        return true
    }

    private var canPay: Bool {
        guard !appState.cartItems.isEmpty else { return false }

        if method == .applePay {
            return true
        }

        let nameOk = !cardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let numberOk = (12...19).contains(cardDigits.count)
        let cvvOk = (3...4).contains(cvvDigits.count)

        return nameOk && numberOk && expiryOk && cvvOk
    }

    var body: some View {
        ZStack {
            backgroundView

            List {
                orderSummarySection
                paymentMethodSection

                if method == .card {
                    cardDetailsSection
                } else {
                    applePaySection
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .safeAreaInset(edge: .bottom) {
                payBar
            }
        }
        .navigationTitle("Payment")
        .alert("Payment Successful ✅", isPresented: $showSuccess) {
            Button("Done") {
                onPaymentSuccess()
                dismiss()
            }
        } message: {
            Text("Your order has been placed.")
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

    // MARK: - Sections
    private var orderSummarySection: some View {
        Section {
            ForEach(appState.cartItems) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.menuItem.name)
                            .font(.headline)
                        Text("Qty: \(item.quantity)")
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                    }
                    Spacer()
                    Text(String(format: "$%.2f", item.menuItem.price * Double(item.quantity)))
                        .fontWeight(.semibold)
                }
            }

            HStack {
                Text("Total")
                    .font(.headline)
                Spacer()
                Text(totalText)
                    .font(.headline)
                    .fontWeight(.bold)
            }
        } header: {
            Text("Order Summary")
        }
    }

    private var paymentMethodSection: some View {
        Section {
            Picker("Payment Method", selection: $method) {
                ForEach(PaymentMethod.allCases) { method in
                    Text(method.rawValue).tag(method)
                }
            }
            .pickerStyle(.segmented)
        } header: {
            Text("Choose Payment Method")
        }
    }

    private var cardDetailsSection: some View {
        Section {
            TextField("Name on Card", text: $cardName)
                .textInputAutocapitalization(.words)

            TextField("Card Number", text: $cardNumber)
                .keyboardType(.numberPad)
                .onChange(of: cardNumber) { newValue in
                    // digits only, format with spaces every 4 digits
                    let digits = newValue.filter { $0.isNumber }
                    var formatted = ""
                    for (i, ch) in digits.enumerated() {
                        if i != 0 && i % 4 == 0 { formatted.append(" ") }
                        if i >= 19 { break }
                        formatted.append(ch)
                    }
                    if cardNumber != formatted {
                        cardNumber = formatted
                    }
                }

            HStack {
                TextField("MM/YY", text: $expiry)
                    .keyboardType(.numbersAndPunctuation)
                    .onChange(of: expiry) { newValue in
                        let digits = newValue.filter { $0.isNumber }
                        var result = ""
                        for (i, ch) in digits.enumerated() {
                            if i == 2 { result.append("/") }
                            if i >= 4 { break }
                            result.append(ch)
                        }
                        if expiry != result {
                            expiry = result
                        }
                    }

                TextField("CVV", text: $cvv)
                    .keyboardType(.numberPad)
                    .onChange(of: cvv) { newValue in
                        let digits = newValue.filter { $0.isNumber }
                        let trimmed = String(digits.prefix(4))
                        if cvv != trimmed {
                            cvv = trimmed
                        }
                    }
            }
        } header: {
            Text("Card Details")
        } footer: {
            Text("This is a demo payment screen for the assignment (no real processing).")
        }
    }

    private var applePaySection: some View {
        Section {
            HStack(spacing: 10) {
                Image(systemName: "applelogo")
                    .font(.title3)
                Text("Apple Pay")
                    .font(.headline)
                Spacer()
                Text("Available")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Apple Pay")
        } footer: {
            Text("This simulates Apple Pay selection for UI/UX purposes.")
        }
    }

    // MARK: - Pay Bar
    private var payBar: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Total")
                    .font(.headline)
                Spacer()
                Text(totalText)
                    .font(.headline)
                    .fontWeight(.bold)
            }

            Button {
                payNow()
            } label: {
                if isPaying {
                    HStack {
                        ProgressView()
                        Text("Processing...")
                    }
                } else {
                    if method == .applePay {
                        HStack {
                            Image(systemName: "applelogo")
                            Text("Pay with Apple Pay")
                        }
                    } else {
                        Text("Pay with Card")
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isPaying || !canPay)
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

    // MARK: - Action
    private func payNow() {
        isPaying = true

        appState.checkout(
            customerName: customerName,
            address: address,
            phone: phone,
            allergyInfo: allergyInfo
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            isPaying = false
            showSuccess = true
        }
    }
}
