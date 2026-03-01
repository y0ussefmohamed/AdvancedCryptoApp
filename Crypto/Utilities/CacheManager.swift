//
//  LocalFileManager.swift
//  Crypto
//
//  Created by Youssef Mohamed on 28/01/2026.
//

import Foundation
import SwiftUI
import Combine

class CacheManager {
    static let instance = CacheManager()
    
    private init() { }
    
    private var cacheStorage: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        
        cache.countLimit = 250 // Maximum 250 images
        cache.totalCostLimit = 1024 * 1024 * 250 // Roughly 250MB
        return cache
    }()
    
    func saveImage(image: UIImage, imageName: String) {
        let key = NSString(string: imageName)
        cacheStorage.setObject(image, forKey: key)
    }
    
    func getImage(imageName: String) -> UIImage? {
        let key = NSString(string: imageName)
        return cacheStorage.object(forKey: key)
    }
    
    func removeImage(imageName: String) {
        let key = NSString(string: imageName)
        cacheStorage.removeObject(forKey: key)
    }
}
