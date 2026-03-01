//
//  BuyCryptoView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 31/01/2026.
//

import SwiftUI

struct BuyCryptoView: View {
    @EnvironmentObject var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss
    
    let coin: CoinModel
    let onPurchaseComplete: (Double) -> Void
    
    // MARK: - State
    @State private var selectedPaymentMethod: PaymentMethod = .creditCard
    @State private var isProcessing: Bool = false
    @State private var showSuccess: Bool = false
    
    // MARK: - Computed Properties
    private var purchaseAmount: Double {
        Double(viewModel.quantityText) ?? 0
    }
    
    private var cryptoQuantity: Double {
        guard coin.currentPrice > 0 else { return 0 }
        return purchaseAmount / coin.currentPrice
    }
    
    private var networkFee: Double {
        purchaseAmount * 0.005 // 0.5% network fee
    }
    
    private var serviceFee: Double {
        purchaseAmount * 0.015 // 1.5% service fee
    }
    
    private var totalCost: Double {
        purchaseAmount + networkFee + serviceFee
    }
    
    private var isValidPurchase: Bool {
        purchaseAmount >= 10 && selectedPaymentMethod != .bankTransfer
    }
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                Color.theme.background
                    .ignoresSafeArea()
                
                if showSuccess {
                    successView
                        .transition(.scale.combined(with: .opacity))
                } else {
                    purchaseContent
                        .transition(.opacity)
                }
            }
            .navigationTitle("Buy \(coin.symbol.uppercased())")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundStyle(Color.theme.accent)
                    }
                }
            }
            .disabled(isProcessing)
        }
    }
}

// MARK: - Subviews
extension BuyCryptoView {
    
    private var purchaseContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                coinInfoCard
                
                amountInputSection
                
                paymentMethodSection
                
                feeBreakdownSection
                
                confirmButton
            }
            .padding()
        }
    }
    
    // MARK: - Coin Info Card
    private var coinInfoCard: some View {
        HStack(spacing: 16) {
            CoinImageView(coin: coin)
                .frame(width: 60, height: 60)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(coin.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.theme.accent)
                
                Text(coin.symbol.uppercased())
                    .font(.subheadline)
                    .foregroundStyle(Color.theme.secondaryText)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(coin.currentPrice.asCurrencyWith6Decimals())
                    .font(.headline)
                    .foregroundStyle(Color.theme.accent)
                
                if let priceChange = coin.priceChangePercentage24H {
                    HStack(spacing: 4) {
                        Image(systemName: priceChange >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(priceChange.asPercentString())
                    }
                    .font(.caption)
                    .foregroundStyle(priceChange >= 0 ? Color.theme.appGreen : Color.theme.appRed)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.background)
                .shadow(color: Color.theme.accent.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.theme.secondaryText.opacity(0.2), lineWidth: 1)
        )
    }
    
    // MARK: - Amount Input Section
    private var amountInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Purchase Amount")
                .font(.headline)
                .foregroundStyle(Color.theme.accent)
            
            HStack {
                Text("$")
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.theme.secondaryText)
                
                TextField("0.00", text: $viewModel.quantityText)
                    .font(.title)
                    .fontWeight(.semibold)
                    .keyboardType(.decimalPad)
                    .foregroundStyle(Color.theme.accent)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.theme.background)
                    .shadow(color: Color.theme.accent.opacity(0.05), radius: 5, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.theme.secondaryText.opacity(0.2), lineWidth: 1)
            )
            
            // Quick amount buttons
            HStack(spacing: 12) {
                ForEach([50, 100, 250, 500], id: \.self) { amount in
                    quickAmountButton(amount: amount)
                }
            }
            
            // Crypto quantity display
            if purchaseAmount > 0 {
                HStack {
                    Text("You will receive:")
                        .font(.subheadline)
                        .foregroundStyle(Color.theme.secondaryText)
                    
                    Spacer()
                    
                    Text("\(cryptoQuantity, specifier: "%.4f") \(coin.symbol.uppercased())")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.theme.appGreen)
                }
                .padding(.top, 8)
                .transition(.opacity.combined(with: .move(edge: .top)))
                .animation(.easeInOut(duration: 0.2), value: purchaseAmount)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.background)
                .shadow(color: Color.theme.accent.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.theme.secondaryText.opacity(0.2), lineWidth: 1)
        )
    }
    
    private func quickAmountButton(amount: Int) -> some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.quantityText = "\(amount)"
            }
        }) {
            Text("$\(amount)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(purchaseAmount == Double(amount) ? Color.white : Color.theme.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(purchaseAmount == Double(amount) ? Color.theme.appGreen : Color.theme.secondaryText.opacity(0.1))
                )
        }
    }
    
    // MARK: - Payment Method Section
    private var paymentMethodSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Payment Method")
                .font(.headline)
                .foregroundStyle(Color.theme.accent)
            
            VStack(spacing: 8) {
                ForEach(PaymentMethod.allCases, id: \.self) { method in
                    paymentMethodRow(method: method)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.background)
                .shadow(color: Color.theme.accent.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.theme.secondaryText.opacity(0.2), lineWidth: 1)
        )
    }
    
    private func paymentMethodRow(method: PaymentMethod) -> some View {
        Button(action: {
            if method != .bankTransfer {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedPaymentMethod = method
                }
            }
        }) {
            HStack {
                Image(systemName: method.icon)
                    .font(.title3)
                    .foregroundStyle(method == .bankTransfer ? Color.theme.secondaryText.opacity(0.5) : Color.theme.accent)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(method.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(method == .bankTransfer ? Color.theme.secondaryText.opacity(0.5) : Color.theme.accent)
                    
                    if method == .bankTransfer {
                        Text("Coming Soon")
                            .font(.caption2)
                            .foregroundStyle(Color.theme.secondaryText.opacity(0.5))
                    }
                }
                
                Spacer()
                
                if method == .bankTransfer {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(Color.theme.secondaryText.opacity(0.5))
                } else {
                    Image(systemName: selectedPaymentMethod == method ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(selectedPaymentMethod == method ? Color.theme.appGreen : Color.theme.secondaryText.opacity(0.3))
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selectedPaymentMethod == method && method != .bankTransfer ? Color.theme.appGreen.opacity(0.1) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        selectedPaymentMethod == method && method != .bankTransfer ? Color.theme.appGreen.opacity(0.3) : Color.theme.secondaryText.opacity(0.1),
                        lineWidth: 1
                    )
            )
        }
        .disabled(method == .bankTransfer)
    }
    
    // MARK: - Fee Breakdown Section
    private var feeBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fee Breakdown")
                .font(.headline)
                .foregroundStyle(Color.theme.accent)
            
            VStack(spacing: 8) {
                feeRow(title: "Subtotal", amount: purchaseAmount)
                feeRow(title: "Network Fee (0.5%)", amount: networkFee)
                feeRow(title: "Service Fee (1.5%)", amount: serviceFee)
                
                Divider()
                    .background(Color.theme.secondaryText.opacity(0.3))
                
                HStack {
                    Text("Total")
                        .font(.headline)
                        .foregroundStyle(Color.theme.accent)
                    
                    Spacer()
                    
                    Text(totalCost.asCurrencyWith2Decimals())
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.theme.accent)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.background)
                .shadow(color: Color.theme.accent.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.theme.secondaryText.opacity(0.2), lineWidth: 1)
        )
    }
    
    private func feeRow(title: String, amount: Double) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Color.theme.secondaryText)
            
            Spacer()
            
            Text(amount.asCurrencyWith2Decimals())
                .font(.subheadline)
                .foregroundStyle(Color.theme.accent)
        }
    }
    
    // MARK: - Confirm Button
    private var confirmButton: some View {
        VStack(spacing: 8) {
            Button(action: {
                processPurchase()
            }) {
                HStack {
                    if isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.9)
                    } else {
                        Image(systemName: "checkmark.shield.fill")
                        Text("Confirm Purchase")
                            .fontWeight(.bold)
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            isValidPurchase
                                ? LinearGradient(
                                    colors: [Color.theme.appGreen, Color.theme.appGreen.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                  )
                                : LinearGradient(
                                    colors: [Color.theme.secondaryText.opacity(0.3), Color.theme.secondaryText.opacity(0.2)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                  )
                        )
                )
                .shadow(color: isValidPurchase ? Color.theme.appGreen.opacity(0.3) : Color.clear, radius: 10, x: 0, y: 5)
            }
            .disabled(!isValidPurchase || isProcessing)
            .animation(.easeInOut(duration: 0.2), value: isValidPurchase)

            if purchaseAmount > 0 && purchaseAmount < 10 {
                Text("Minimum purchase amount is $10")
                    .font(.caption)
                    .foregroundStyle(Color.theme.appRed)
            }
        }
    }
    
    // MARK: - Success View
    private var successView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Success animation
            ZStack {
                Circle()
                    .fill(Color.theme.appGreen.opacity(0.1))
                    .frame(width: 160, height: 160)
                
                Circle()
                    .fill(Color.theme.appGreen.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Circle()
                    .fill(Color.theme.appGreen)
                    .frame(width: 80, height: 80)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)
            }
            
            VStack(spacing: 12) {
                Text("Purchase Successful!")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.theme.accent)
                
                Text("You bought \(cryptoQuantity, specifier: "%.8f") \(coin.symbol.uppercased())")
                    .font(.subheadline)
                    .foregroundStyle(Color.theme.secondaryText)
                    .multilineTextAlignment(.center)
                
                Text("for \(totalCost.asCurrencyWith2Decimals())")
                    .font(.headline)
                    .foregroundStyle(Color.theme.appGreen)
            }
            
            Spacer()
            
            Button(action: {
                dismiss()
            }) {
                Text("Done")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.theme.appGreen)
                    )
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
    
    // MARK: - Methods
    private func processPurchase() {
        isProcessing = true
        
        // Simulate processing delay (0.8-1.2s)
        let delay = Double.random(in: 0.8...1.2)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                isProcessing = false
                showSuccess = true
            }
            
            // Calculate new holdings
            let currentHoldings = coin.currentHoldings ?? 0
            let newHoldings = currentHoldings + cryptoQuantity
            
            // Notify parent to update portfolio
            onPurchaseComplete(newHoldings)
            
            // Haptic feedback
            HapticManager.notification(type: .success)
        }
    }
}

// MARK: - Payment Method Enum
enum PaymentMethod: CaseIterable {
    case creditCard
    case walletBalance
    case bankTransfer
    
    var title: String {
        switch self {
        case .creditCard: return "Credit / Debit Card"
        case .walletBalance: return "Wallet Balance"
        case .bankTransfer: return "Bank Transfer"
        }
    }
    
    var icon: String {
        switch self {
        case .creditCard: return "creditcard.fill"
        case .walletBalance: return "wallet.pass.fill"
        case .bankTransfer: return "building.columns.fill"
        }
    }
}

// MARK: - Preview
struct BuyCryptoView_Previews: PreviewProvider {
    static var previews: some View {
        BuyCryptoView(coin: dev.coin) { _ in }
            .environmentObject(dev.homeViewModel)
    }
}
