//
//  CoinImageView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 28/01/2026.
//

import SwiftUI

struct CoinImageView: View {
    @StateObject private var viewModel: CoinImageViewModel
    
    init(coin: CoinModel) {
        _viewModel = StateObject(wrappedValue: CoinImageViewModel(coin: coin))
    }
    
    var body: some View {
        ZStack {
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else if viewModel.isLoading {
                ProgressView()
                    .scaledToFit()
            } else {
                EmptyView()
            }
        }
    }
}


struct CoinImageView_Previews: PreviewProvider {
    static var previews: some View {
        CoinImageView(coin: dev.coin)
    }
}
