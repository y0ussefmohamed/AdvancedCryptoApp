//
//  CryptoApp.swift
//  Crypto
//
//  Created by Youssef Mohamed on 13/01/2026.
//

import SwiftUI

@main
struct CryptoApp: App {
    @StateObject private var viewModel = HomeViewModel()
    
    init() {
            UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor : UIColor(Color.theme.accent)]
            UINavigationBar.appearance().titleTextAttributes = [.foregroundColor : UIColor(Color.theme.accent)]
            UINavigationBar.appearance().tintColor = UIColor(Color.theme.accent)
            UITableView.appearance().backgroundColor = UIColor.clear
    }
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
                    .navigationBarBackButtonHidden(true)
            }
            .environmentObject(viewModel)
        }
    }
}
