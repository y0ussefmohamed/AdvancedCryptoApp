//
//  SwiftUIView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 29/01/2026.
//

import SwiftUI

struct XMarkButton_Portfolio: View {
    @EnvironmentObject var viewModel: HomeViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Button {
            dismiss()
            viewModel.showPortfolioView = false
        } label: {
            Image(systemName: "xmark")
        }

    }
}


struct XMarkButton_Portfolio_Previews: PreviewProvider {
    static var previews: some View {
        XMarkButton_Portfolio()
            .environmentObject(dev.homeViewModel)
    }
}
