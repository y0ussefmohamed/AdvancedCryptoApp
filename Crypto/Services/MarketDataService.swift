//
//  MarketDataService.swift
//  Crypto
//
//  Created by Youssef Mohamed on 28/01/2026.
//

import Foundation
import Combine

@MainActor
class MarketDataService {
    @Published var marketData: MarketDataModel? = nil
    var marketDataSubscription: Cancellable? = nil
    
    init() {
        getData()
    }
    
    func getData() {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/global") else { return }
        
        marketDataSubscription = NetworkingManager.download(url: url)
            .decode(type: GlobalData.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: NetworkingManager.handleCompletion,
                  receiveValue: { [weak self] (returnedGlobal: GlobalData) in
                guard let self else { return }
                
                self.marketData = returnedGlobal.data
                self.marketDataSubscription?.cancel()
            })
    }
}
