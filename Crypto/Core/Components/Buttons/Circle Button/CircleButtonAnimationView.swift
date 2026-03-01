//
//  CircleButtonAnimationView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 13/01/2026.
//

import SwiftUI

struct CircleButtonAnimationView: View {
    @Binding var animate: Bool // @Binding means it will be binded to another value in another view, which is $showPortfolio var in HomeView()
    
    var body: some View {
        Circle()
            .stroke(lineWidth: 5)
            .scale(animate ? 1.0 : 0.0)
            .opacity(animate ? 0.0 : 1.0)
            .animation(.easeOut(duration: 1.0), value: animate)
    }
}

#Preview {
    CircleButtonAnimationView(animate: .constant(false))
}
