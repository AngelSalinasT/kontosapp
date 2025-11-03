//
//  UpcomingPaymentRow.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI

struct UpcomingPaymentRow: View {
    let payment: UpcomingPayment
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(payment.card.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text("Vence: \(payment.dueDate.mediumDateString())")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(payment.amount.currencyString())
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(daysText)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(urgencyColor.opacity(0.2))
                    .foregroundColor(urgencyColor)
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, Constants.UI.smallSpacing)
    }
    
    private var daysText: String {
        if payment.daysUntilDue == 0 {
            return "Hoy"
        } else if payment.daysUntilDue == 1 {
            return "Mañana"
        } else {
            return "\(payment.daysUntilDue) días"
        }
    }
    
    private var urgencyColor: Color {
        switch payment.daysUntilDue {
        case 0:
            return .red
        case 1...3:
            return .orange
        case 4...7:
            return .yellow
        default:
            return .green
        }
    }
}