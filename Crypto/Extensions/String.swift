//
//  String.swift
//  Crypto
//
//  Created by Youssef Mohamed on 01/02/2026.
//

import Foundation


extension String {
    var removingHTMLOccurances: String {
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
}
