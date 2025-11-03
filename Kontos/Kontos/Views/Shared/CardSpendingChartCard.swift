//
//  CardSpendingChartCard.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import Charts

struct CardSpendingChartCard: View {
    let data: [CardSpendingData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.UI.mediumSpacing) {
            Text("Gastos por Tarjeta")
                .font(.headline)
            
            Chart(data) { item in
                SectorMark(
                    angle: .value("Monto", item.amount),
                    innerRadius: .ratio(0.5),
                    angularInset: 2
                )
                .foregroundStyle(cardColor(for: item.card))
                .opacity(0.8)
            }
            .frame(height: 200)
            .chartLegend(position: .bottom, alignment: .leading) {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], alignment: .leading, spacing: 8) {
                    ForEach(data) { item in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(cardColor(for: item.card))
                                .frame(width: 12, height: 12)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.card.name)
                                    .font(.caption)
                                    .lineLimit(1)
                                
                                Text(item.amount.currencyString())
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .cardStyle()
    }
    
    private func cardColor(for card: Card) -> Color {
        if let colorHex = card.colorHex {
            return Color(hex: colorHex) ?? .accentColor
        }
        
        let colorIndex = abs(card.name.hashValue) % Color.cardColors.count
        return Color.cardColors[colorIndex]
    }
}