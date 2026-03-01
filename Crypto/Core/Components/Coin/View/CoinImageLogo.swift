//
//  CoinImageLogo.swift
//  Crypto
//
//  Created by Youssef Mohamed on 29/01/2026.
//

import SwiftUI

struct CoinImageLogo: View {
    let coin: CoinModel
    
    var body: some View {
        VStack {
            CoinImageView(coin: coin)
                .frame(width: 50, height: 50)
            
            Text(coin.symbol.uppercased())
                .font(.headline)
                .foregroundStyle(Color.theme.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            
            Text(coin.name)
                .font(.caption)
                .foregroundStyle(Color.theme.secondaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .multilineTextAlignment(.center)
        }
    }
}

struct CoinImageLogo_Previews: PreviewProvider {
    static var previews: some View {
        CoinImageLogo(coin: dev.coin)
    }
}
