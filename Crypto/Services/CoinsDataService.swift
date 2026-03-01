//
//  CoinsDataService.swift
//  Crypto
//
//  Created by Youssef Mohamed on 27/01/2026.
//

import Foundation
import Combine

@MainActor
class CoinsDataService {
    @Published var coins: [CoinModel] = []
    var coinSubscription: AnyCancellable?
    
    init() {
        getCoins()
    }
    
    func getCoins() {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=250&page=1&sparkline=true&price_change_percentage=24h") else { return }
        
        coinSubscription = NetworkingManager.download(url: url)
            .decode(type: [CoinModel].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: NetworkingManager.handleCompletion , receiveValue: { [weak self] (returnedCoins) in
                guard let self else { return }
                
                self.coins = returnedCoins
                self.coinSubscription?.cancel()
            })
    }
}
