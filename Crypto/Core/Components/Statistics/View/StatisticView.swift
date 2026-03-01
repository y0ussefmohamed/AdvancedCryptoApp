//
//  StatisticsView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 24/01/2026.
//

import SwiftUI

struct StatisticView: View {
    let stat: StatisticModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(stat.title)
                .font(.caption)
                .foregroundStyle(Color.theme.secondaryText)
            
            Text(stat.value)
                .font(.headline)
                .foregroundStyle(.accent)
            
            HStack {
                Image(systemName: "triangle.fill")
                    .font(.caption2)
                    .rotationEffect(
                        Angle(degrees:(stat.percentageChange ?? 0) >= 0 ? 0 : 180)
                    )
                
                Text(stat.percentageChange?.asPercentString() ?? "")
                    .font(.caption)
            }
            .foregroundStyle((stat.percentageChange ?? 0) >= 0 ? Color.theme.appGreen : Color.theme.appRed)
            .opacity(stat.percentageChange == nil ? 0.0 : 1.0)
        }
    }
}


struct StatisticsView_Previews: PreviewProvider {
    static var previews: some View {
        StatisticView(stat: dev.stat2)
    }
}
