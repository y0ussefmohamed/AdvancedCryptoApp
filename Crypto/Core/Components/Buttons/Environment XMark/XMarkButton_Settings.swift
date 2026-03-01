//
//  XMarkButton 2.swift
//  Crypto
//
//  Created by Youssef Mohamed on 30/01/2026.
//


//
//  SwiftUIView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 29/01/2026.
//

import SwiftUI

struct XMarkButton_Settings: View {
    @EnvironmentObject var viewModel: HomeViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Button {
            dismiss()
            viewModel.showSettingsView = false
        } label: {
            Image(systemName: "xmark")
        }

    }
}


struct XMarkButton_Settings_Previews: PreviewProvider {
    static var previews: some View {
        XMarkButton_Settings()
            .environmentObject(dev.homeViewModel)
    }
}
