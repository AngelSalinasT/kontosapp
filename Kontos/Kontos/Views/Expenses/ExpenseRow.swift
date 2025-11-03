//
//  ExpenseRow.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI

struct ExpenseRow: View {
    let expense: Expense
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(expense.category)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(categoryColor.opacity(0.2))
                    .foregroundColor(categoryColor)
                    .cornerRadius(8)
                
                HStack {
                    Text(expense.card.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(expense.date.shortDateString())
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(expense.amount.currencyString())
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var categoryColor: Color {
        // Simple color mapping for categories
        switch expense.category {
        case "Alimentación":
            return .green
        case "Transporte":
            return .blue
        case "Entretenimiento":
            return .purple
        case "Salud":
            return .red
        case "Compras":
            return .orange
        case "Servicios":
            return .teal
        case "Educación":
            return .indigo
        case "Hogar":
            return .brown
        default:
            return .gray
        }
    }
}