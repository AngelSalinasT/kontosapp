//
//  CategoryChartCard.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import Charts

struct CategoryChartCard: View {
    let data: [CategorySpendingData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.UI.mediumSpacing) {
            Text("Gastos por Categoría")
                .font(.headline)
            
            Chart(data.prefix(8)) { item in
                BarMark(
                    x: .value("Categoría", item.category),
                    y: .value("Monto", item.amount)
                )
                .foregroundStyle(.linearGradient(
                    colors: [.accentColor, .accentColor.opacity(0.7)],
                    startPoint: .bottom,
                    endPoint: .top
                ))
                .cornerRadius(4)
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel() {
                        if let category = value.as(String.self) {
                            Text(category)
                                .font(.caption2)
                                .rotationEffect(.degrees(-45))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisValueLabel() {
                        if let amount = value.as(Double.self) {
                            Text(amount.compactCurrencyString())
                                .font(.caption2)
                        }
                    }
                }
            }
        }
        .cardStyle()
    }
}