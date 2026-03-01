//
//  CoinRowView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 27/01/2026.
//

import SwiftUI

struct CoinRowView: View {
    @Binding var showHoldings: Bool
    let coin: CoinModel
    
    var body: some View {
        HStack(spacing: 0) {
            leftColumn
            
            Spacer()
            
            if showHoldings {
                centerColumn
            }
            
            Spacer()
            
            rightColumn
        }
        .font(.subheadline)
        .background(Color.theme.background)
    }
}

extension CoinRowView {
    
    private var leftColumn: some View {
        HStack(spacing: 0) {
            Text("\(coin.rank)")
                .font(.caption)
                .foregroundColor(Color.theme.secondaryText)
                .frame(minWidth: 30)
            
            Circle()
                .frame(width: 30, height: 30)
                .overlay {
                    CoinImageView(coin: coin)
                }
            
            Text(coin.symbol.uppercased())
                .font(.headline)
                .padding(.leading, 6)
                .foregroundColor(Color.theme.accent)
        }
    }
    
    private var centerColumn: some View {
        VStack(alignment: .trailing) {
            Text(coin.currentHoldingsValue.asCurrencyWith2Decimals())
                .bold()
            Text((coin.currentHoldings ?? 0).asNumberString())
        }
        .foregroundColor(Color.theme.accent)
        .frame(width: UIScreen.main.bounds.width / 3, alignment: .trailing)
    }
    
    private var rightColumn: some View {
        VStack(alignment: .trailing) {
            Text(coin.currentPrice.asCurrencyWith2Decimals())
                .bold()
                .foregroundColor(Color.theme.accent)
            Text(coin.priceChangePercentage24H?.asPercentString() ?? "")
                .foregroundColor(
                    (coin.priceChangePercentage24H ?? 0 >= 0) ?
                    Color.theme.appGreen :
                        Color.theme.appRed
                )
        }
        .frame(width: UIScreen.main.bounds.width / 3.5, alignment: .trailing)
    }
    
}



struct CoinRowView_Preview: PreviewProvider {
    static var previews: some View {
        CoinRowView(showHoldings: .constant(true), coin: dev.coin)
    }
}
