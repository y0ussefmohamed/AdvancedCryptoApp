//
//  PortfolioView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 29/01/2026.
//

import SwiftUI

struct PortfolioView: View {
    @EnvironmentObject private var viewModel: HomeViewModel
    
    @State private var selectedCoin: CoinModel? = nil
    @State private var showCheckmark: Bool = false
    @State private var showBuySheet: Bool = false
    
    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()
                .sheet(isPresented: $showBuySheet) {
                    if let coin = selectedCoin {
                        BuyCryptoView(coin: coin) { newAmount in
                            handlePurchaseComplete(amount: newAmount)
                        }
                    }
                }
            
            NavigationView {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        SearchBarView(textField: $viewModel.searchText)
                        
                        coinLogosList
                        
                        if selectedCoin != nil {
                            portfolioInputSection
                            
                            buyButtonSection
                        }
                    }
                }
                
                .navigationTitle("Edit Portfolio")
                .toolbar(content: {
                    ToolbarItem(placement: .topBarLeading, content: { XMarkButton_Portfolio() })
                })
                .onChange(of: viewModel.searchText) { oldValue, newValue in
                    if newValue.isEmpty {
                        removeSelectedCoin()
                    }
                }
            }
        }
    }
}

extension PortfolioView {
    private var coinLogosList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 5) {
                ForEach(viewModel.coins) { coin in
                    CoinImageLogo(coin: coin)
                        .frame(width: 75)
                        .padding(5)
                        .onTapGesture {
                            withAnimation(.easeIn) {
                                updateSelectedCoin(coin: coin)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(selectedCoin?.id == coin.id ? Color.theme.secondaryText : Color.clear)
                        )
                }
            }
        }
        .padding()
    }
    
    private var portfolioInputSection: some View {
        VStack(spacing: 16) {
            // Calculator Header
            HStack {
                Image(systemName: "function")
                    .font(.title3)
                    .foregroundStyle(Color.theme.appGreen)
                
                Text("Crypto Calculator")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.theme.accent)
                
                Spacer()
                
                if let priceChange = selectedCoin?.priceChangePercentage24H {
                    HStack(spacing: 4) {
                        Image(systemName: priceChange >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(priceChange.asPercentString())
                    }
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(priceChange >= 0 ? Color.theme.appGreen : Color.theme.appRed)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill((priceChange >= 0 ? Color.theme.appGreen : Color.theme.appRed).opacity(0.15))
                    )
                }
            }
            
            // Current Price Display
            HStack {
                Text("1 \(selectedCoin?.symbol.uppercased() ?? "") =")
                    .font(.subheadline)
                    .foregroundStyle(Color.theme.secondaryText)
                
                Spacer()
                
                Text(selectedCoin?.currentPrice.asCurrencyWith6Decimals() ?? "")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.theme.accent)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.theme.secondaryText.opacity(0.05))
            )
            
            // USD Input
            VStack(alignment: .leading, spacing: 8) {
                Text("Enter USD Amount")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.theme.secondaryText)
                
                HStack {
                    Text("$")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.theme.secondaryText)
                    
                    TextField("0.00", text: $viewModel.quantityText)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .keyboardType(.decimalPad)
                        .foregroundStyle(Color.theme.accent)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.theme.secondaryText.opacity(0.3), lineWidth: 1)
                )
            }
            
            // Conversion Arrow
            Image(systemName: "arrow.down.circle.fill")
                .font(.title2)
                .foregroundStyle(Color.theme.appGreen)
            
            // Crypto Output
            VStack(alignment: .leading, spacing: 8) {
                Text("You Will Receive")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.theme.secondaryText)
                
                HStack {
                    if let coin = selectedCoin {
                        CoinImageView(coin: coin)
                            .id(coin.id)
                            .frame(width: 28, height: 28)
                    }
                    
                    Text(getCryptoQuantity(), format: .number.precision(.fractionLength(0...8)))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.theme.appGreen)
                    
                    Text(selectedCoin?.symbol.uppercased() ?? "")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundStyle(Color.theme.secondaryText)
                    
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.theme.appGreen.opacity(0.1))
                )
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.quantityText)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.background)
                .shadow(color: Color.theme.accent.opacity(0.08), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.theme.secondaryText.opacity(0.1), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    private var buyButtonSection: some View {
        VStack(spacing: 16) {
            Button(action: {
                showBuySheet = true
            }) {
                HStack {
                    Image(systemName: "cart.fill.badge.plus")
                        .font(.headline)
                    
                    Text("Buy \(selectedCoin?.symbol.uppercased() ?? "")")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [Color.theme.appGreen, Color.theme.appGreen.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: Color.theme.appGreen.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .padding(.horizontal)
            
            Text("Quick purchase with mock payment")
                .font(.caption)
                .foregroundStyle(Color.theme.secondaryText)
        }
        .padding(.vertical)
    }
    
    private var trailingNavBarButtons: some View {
            HStack(spacing: 10) {
                Image(systemName: "checkmark")
                    .opacity(showCheckmark ? 1.0 : 0.0)
                
                Button(action: {
                    saveButtonPressed()
                }, label: {
                    Text("Save".uppercased())
                })
                .opacity(
                    (selectedCoin != nil && selectedCoin?.currentHoldings != Double(viewModel.quantityText)) ?
                        1.0 : 0.0
                )
            }
            .font(.headline)
        }
    
    
    private func saveButtonPressed() {
        guard let coin = selectedCoin, let amount = Double(viewModel.quantityText) else { return }
        
        // Save
        viewModel.updatePortfolio(coin: coin, amount: amount)
        
        // Show Checkmark
        withAnimation(.easeIn) {
            showCheckmark = true
            removeSelectedCoin()
        }
        
        // Hide Keyboard
        UIApplication.shared.endEditing()
        
        // Hide Checkmark
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.easeOut) {
                showCheckmark = false
            }
        }
    }
    
    private func updateSelectedCoin(coin: CoinModel) {
        self.selectedCoin = coin
        viewModel.quantityText = "" // Clear for fresh calculator input
    }
    
    private func removeSelectedCoin() {
        selectedCoin = nil
        viewModel.searchText = ""
    }
    
    private func getCurrentValue() -> Double {
        if let quantity = Double(viewModel.quantityText) {
            return quantity * (selectedCoin?.currentPrice ?? 0)
        }
        return 0
    }
    
    private func getCryptoQuantity() -> Double {
        guard let usdAmount = Double(viewModel.quantityText),
              let price = selectedCoin?.currentPrice,
              price > 0 else { return 0 }
        return usdAmount / price
    }
    
    private func handlePurchaseComplete(amount: Double) {
        guard let coin = selectedCoin else { return }
        
        // Update the quantity text to show equivalent USD value of new holdings
        if let price = selectedCoin?.currentPrice {
            let usdValue = amount * price
            viewModel.quantityText = String(format: "%.2f", usdValue)
        }
        
        // Save to portfolio
        viewModel.updatePortfolio(coin: coin, amount: amount)
        
        // Show checkmark animation
        withAnimation(.easeIn) {
            showCheckmark = true
        }
        
        // Hide Keyboard
        UIApplication.shared.endEditing()
        
        // Hide Checkmark after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut) {
                showCheckmark = false
            }
        }
    }
}

struct PortfolioView_Previews: PreviewProvider {
    static var previews: some View {
        PortfolioView()
            .environmentObject(dev.homeViewModel)
    }
}

