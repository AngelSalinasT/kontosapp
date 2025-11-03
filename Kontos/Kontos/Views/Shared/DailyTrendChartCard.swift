//
//  DailyTrendChartCard.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import Charts

struct DailyTrendChartCard: View {
    let data: [DailySpendingData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.UI.mediumSpacing) {
            Text("Tendencia Diaria")
                .font(.headline)
            
            Chart(data) { item in
                LineMark(
                    x: .value("Fecha", item.date),
                    y: .value("Acumulado", item.cumulativeAmount)
                )
                .foregroundStyle(.linearGradient(
                    colors: [.accentColor, .blue],
                    startPoint: .leading,
                    endPoint: .trailing
                ))
                .lineStyle(StrokeStyle(lineWidth: 3))
                
                AreaMark(
                    x: .value("Fecha", item.date),
                    y: .value("Acumulado", item.cumulativeAmount)
                )
                .foregroundStyle(.linearGradient(
                    colors: [.accentColor.opacity(0.3), .blue.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
            }
            .frame(height: 180)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { value in
                    AxisValueLabel(format: .dateTime.day())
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