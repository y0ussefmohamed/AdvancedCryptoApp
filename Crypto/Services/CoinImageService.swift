//
//  CoinImageService.swift
//  Crypto
//
//  Created by Youssef Mohamed on 28/01/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class CoinImageService {
    @Published var image: UIImage? = nil
    private var imageSubscription: AnyCancellable?
    
    private let coin: CoinModel
    private let cacheManager = CacheManager.instance
    private let folderName = "coin_images"
    
    init(coin: CoinModel) {
        self.coin = coin
        getCoinImage()
    }
    
    private func getCoinImage() {
        if let savedImage = cacheManager.getImage(imageName: coin.id) {
            self.image = savedImage
        } else {
            downloadCoinImage()
        }
    }
    
    private func downloadCoinImage() {
        guard let url = URL(string: coin.image) else { return }
        
        imageSubscription = NetworkingManager.download(url: url)
            .tryMap(mapDataToUIImage)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: NetworkingManager.handleCompletion , receiveValue: { [weak self] (returnedImage) in
                guard let self, let returnedImage else { return }
                
                self.image = returnedImage
                self.imageSubscription?.cancel()
                cacheManager.saveImage(image: returnedImage, imageName: self.coin.id)
            })
    }
    
    private func mapDataToUIImage(data: Data) -> UIImage? {
        return UIImage(data: data)
    }
}
