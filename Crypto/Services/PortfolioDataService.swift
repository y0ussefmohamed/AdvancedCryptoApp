//
//  PortfolioDataService.swift
//  Crypto
//
//  Created by Youssef Mohamed on 29/01/2026.
//

import Foundation
import Combine
import SwiftUI
import CoreData

class PortfolioDataService {
    let manager = CoreDataManager.shared
    
    @Published var portfolioEntities: [PortfolioEntity] = []
    
    init() {
        self.getPortfolioCoins()
    }
    
    // MARK: - Public
    func updatePortfolio(coin: CoinModel, amount: Double)
    {
        if let entity = portfolioEntities.first(where: { $0.coinID == coin.id }) { // Entity Exists
            if amount > 0 {
                update(entity: entity, amount: amount)
            }
            else {
                delete(entity: entity)
            }
        }
        else { // Entity doesn't Exist
            add(coin: coin, amount: amount)
        }
    }
    
    // MARK: - PRIVATE
    private func getPortfolioCoins() {
        let request = NSFetchRequest<PortfolioEntity>(entityName: "PortfolioEntity")
        
        do {
            portfolioEntities = try manager.context.fetch(request)
        } catch let error {
            print(error.localizedDescription)
        }
    }
    
    private func add(coin: CoinModel, amount: Double) {
        let entity = PortfolioEntity(context: manager.context)
        entity.coinID = coin.id
        entity.amount = amount
        
        save()
    }
    
    private func update(entity: PortfolioEntity, amount: Double) {
        entity.amount = amount
        
        save()
    }
    
    private func delete(entity: PortfolioEntity) {
        manager.container.viewContext.delete(entity)
        
        save()
    }
    
    private func save() {
        do {
            try manager.context.save()
            getPortfolioCoins() // New List
        } catch let error {
            print("Failed to save data: \(error)")
        }
    }
}
