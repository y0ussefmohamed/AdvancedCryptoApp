//
//  HapticManager.swift
//  Crypto
//
//  Created by Youssef Mohamed on 29/01/2026.
//


import Foundation
import SwiftUI

class HapticManager {
    static private let generator = UINotificationFeedbackGenerator()
    
    static func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        generator.notificationOccurred(type)
    }
}
