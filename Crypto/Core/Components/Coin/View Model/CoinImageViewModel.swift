//
//  CoinImageViewModel.swift
//  Crypto
//
//  Created by Youssef Mohamed on 28/01/2026.
//

import Foundation
import SwiftUI
import Combine

class CoinImageViewModel: ObservableObject {
    @Published var image: UIImage? = nil
    @Published var isLoading: Bool = false
        
    private let dataService: CoinImageService
    var cancellables: Set<AnyCancellable> = []
    
    init(coin: CoinModel) {
        dataService = CoinImageService(coin: coin)
        
        self.isLoading = true
        addSubscribers()
    }
    
    func addSubscribers() {
        dataService.$image
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                self?.image = image
                self?.isLoading = false
            }.store(in: &cancellables)
    }
}
