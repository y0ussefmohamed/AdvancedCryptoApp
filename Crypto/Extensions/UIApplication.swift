//
//  UIApplication.swift
//  Crypto
//
//  Created by Youssef Mohamed on 28/01/2026.
//

import Foundation
import SwiftUI

extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
