//
//  SearchBarView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 28/01/2026.
//

import SwiftUI

struct SearchBarView: View {
    @Binding var textField: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(textField.isEmpty ? Color.theme.secondaryText : Color.theme.accent)
            
            TextField("Search by name or symbol...", text: $textField)
                .foregroundStyle(Color.theme.accent)
                .autocorrectionDisabled(true)
                .overlay(
                    Image(systemName: "xmark")
                        .padding()
                        .offset(x: 10)
                        .foregroundStyle(.gray)
                        .opacity(textField.isEmpty ? 0.0 : 1.0)
                        .onTapGesture {
                            UIApplication.shared.endEditing()
                            textField = ""
                        }
                    , alignment: .trailing
                )
        }
        .font(.headline)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.theme.background)
                .shadow(color: Color.theme.accent.opacity(0.25), radius: 10)
        )
        .padding()
    }
}


struct SearchBarView_Previews: PreviewProvider {
    static var previews: some View {
        SearchBarView(textField: .constant(""))
    }
}
