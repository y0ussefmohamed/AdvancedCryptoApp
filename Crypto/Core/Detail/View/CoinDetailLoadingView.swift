//
//  CoinDetailLoadingView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 30/01/2026.
//

import Foundation
import SwiftUI

struct CoinDetailLoadingView: View {
    @Binding var coin: CoinModel?

    var body: some View {
        ZStack {
            if let coin = coin {
                DetailView(coin: coin)
            }
        }
    }
}

struct CoinDetailLoadingView_Previews: PreviewProvider {
    static var previews: some View {
        CoinDetailLoadingView(coin: .constant(dev.coin))
    }
}
