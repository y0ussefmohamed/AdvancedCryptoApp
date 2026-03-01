//
//  HomeViewModel.swift
//  Crypto
//
//  Created by Youssef Mohamed on 27/01/2026.
//

import Foundation
import Combine
import SwiftUI

class HomeViewModel: ObservableObject
{
    @Published var searchText: String = ""
    @Published var stats: [StatisticModel] = []
    @Published var coins: [CoinModel] = []
    @Published var portfolioCoins: [CoinModel] = []
    @Published var isRefreshingList: Bool = false
    @Published var showSettingsView: Bool = false
    @Published var showPortfolioView: Bool = false
    @Published var sortOption: SortOption = .holdings
    @Published var quantityText: String = ""
    
    let coinsDataService: CoinsDataService = CoinsDataService()
    let marketDataService: MarketDataService = MarketDataService()
    let portfolioDataService: PortfolioDataService = PortfolioDataService()
    
    private var cancellables: Set<AnyCancellable> = []
    
    enum SortOption { case rank, rankReversed, holdings, holdingsReversed, price, priceReversed }
        
    init() {
        self.addSubscribers()
    }
    
    func updatePortfolio(coin: CoinModel, amount: Double) {
        portfolioDataService.updatePortfolio(coin: coin, amount: amount)
    }
    
    func reloadData() {
        isRefreshingList = true
        
        coinsDataService.getCoins()
        marketDataService.getData()
        HapticManager.notification(type: .success)
        
        sortOption = .rank
    }
    
    func deleteCoin(at offsets: IndexSet) {
        for index in offsets {
            let coin = portfolioCoins[index]
            portfolioDataService.updatePortfolio(coin: coin, amount: 0)
        }
    }
    
    // MARK: - PRIVATE
    
    private func addSubscribers() {
        /// Why? The filter needs to run if the user types (search text changes) OR if the API returns new data (coins array changes) OR if the sortOption changes. combineLatest passes the three values down the pipeline as a tuple: (String, [CoinModel], SortOption).
        $searchText
            .combineLatest(coinsDataService.$coins, $sortOption) // Combines $searchText and sortOption with the array of coins
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main) // Wait 0.5 Seconds before subscribing/filtering
            .map(mapToFilterAndSortCoins)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (returnedCoins) in
                self?.coins = returnedCoins
            }
            .store(in: &cancellables)
        
        $coins
            .combineLatest(portfolioDataService.$portfolioEntities)
            .map(mapPortfolioEntityToCoins)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (returnedCoins) in
                guard let self else { return }
                self.portfolioCoins = self.holdingsSort(for: returnedCoins)
            }
            .store(in: &cancellables)
        
        marketDataService.$marketData
            .combineLatest($portfolioCoins)
            .map(mapGlobalMarketDataToStatistics)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (stats: [StatisticModel]) in
                self?.stats = stats
                self?.isRefreshingList = false
            }
            .store(in: &cancellables)
    }
    
    // MARK: - MAPPING
    
    private func mapToFilterAndSortCoins(text: String, coins: [CoinModel], sortOption: SortOption) -> [CoinModel] {
        var filteredCoins = filterCoins(text: text, coins: coins)
        
        switch sortOption {
            case .rank, .holdings:
                filteredCoins.sort(by: { $0.rank < $1.rank })
            case .rankReversed, .holdingsReversed:
                filteredCoins.sort(by: { $0.rank > $1.rank })
            case .price:
                filteredCoins.sort(by: { $0.currentPrice > $1.currentPrice })
            case .priceReversed:
                filteredCoins.sort(by: { $0.currentPrice < $1.currentPrice })
        }
        
        return filteredCoins
    }
    
    private func holdingsSort(for coins: [CoinModel]) -> [CoinModel] {
        switch sortOption {
            case .holdings:
            return coins.sorted(by: { $0.currentHoldings ?? 0 > $1.currentHoldings ?? 0})
            case .holdingsReversed:
                return coins.sorted(by: { $0.currentHoldings ?? 0 < $1.currentHoldings ?? 0 })
            default :
                return coins
        }
    }
    
    private func filterCoins(text: String, coins: [CoinModel]) -> [CoinModel] {
        guard !text.isEmpty else { return coins }
        
        let filteredCoins: [CoinModel] = coins.filter { (coin) -> Bool in /// It loops through every coin in the list and decides to keep it (true) or discard it (false).
            return coin.name.lowercased().contains(text.lowercased())   ||
                   coin.symbol.lowercased().contains(text.lowercased()) ||
                   coin.id.lowercased().contains(text.lowercased())
        }
        
        return filteredCoins
    }
    
    private func mapPortfolioEntityToCoins(coins: [CoinModel], portfolioEntities: [PortfolioEntity]) -> [CoinModel] {
        /// For each coin check if it is in the portfolio entity array, if so then make a new coin model but with a holdings amount
        coins
            .compactMap { (coin) -> CoinModel? in
                guard let entity = portfolioEntities.first(where: { $0.coinID == coin.id }) else { return nil }
                return coin.updateHoldings(amount: entity.amount)
            }
        /// compactMap return an array of coins that matches the condition at the end
     }
    
    private func mapGlobalMarketDataToStatistics(data: MarketDataModel?, portfolioCoins: [CoinModel]) -> [StatisticModel] {
        var stats: [StatisticModel] = []
        
        guard let data = data else { return stats } /// If there is no data then return empty stats array
        
        let marketCap = StatisticModel(title: "Market Cap", value: data.marketCap, percentageChange: data.marketCapChangePercentage24HUsd)
        let volume = StatisticModel(title: "24h Volume", value: data.volume)
        let btcDominance = StatisticModel(title: "BTC Dominance", value: data.btcDominance)
        
        let portfolioValue = portfolioCoins.map { (coin) -> Double in
            return coin.currentHoldingsValue
        }
        .reduce(0, +)
        
        let previousValue =
                    portfolioCoins
                        .map { (coin) -> Double in
                            let currentValue = coin.currentHoldingsValue
                            let percentChange = coin.priceChangePercentage24H ?? 0 / 100
                            let previousValue = currentValue / (1 + percentChange) 
                            return previousValue
                        }
                        .reduce(0, +)
        
        let percentageChange = ((portfolioValue - previousValue) / previousValue)
        
        let portfolio = StatisticModel(title: "Portfolio Value", value: portfolioValue.asCurrencyWith2Decimals(), percentageChange: percentageChange)
        
        stats.append(contentsOf: [marketCap, volume, btcDominance, portfolio])
        
        return stats
    }
}

