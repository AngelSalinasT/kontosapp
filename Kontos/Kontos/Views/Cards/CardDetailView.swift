//
//  CardDetailView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import SwiftData

struct CardDetailView: View {
    @Query private var currentPeriodExpenses: [Expense]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    private let card: Card
    @State private var totalSpent: Double = 0
    
    init(card: Card) {
        self.card = card
        
        // Captura valores simples (recomendado por SwiftData)
        let cardID = card.id
        let period = card.currentBillingPeriod
        let start = period.start
        let end = period.end
        
        _currentPeriodExpenses = Query(
            filter: #Predicate<Expense> { e in
                e.card.id == cardID && e.date >= start && e.date <= end
            },
            sort: [SortDescriptor(\.date, order: .reverse)]
        )
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Constants.UI.sectionSpacing) {
                    cardPreviewSection
                    billingInfoSection
                    currentPeriodSection
                    expensesListSection
                }
                .padding()
            }
            .navigationTitle(card.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                totalSpent = currentPeriodExpenses.reduce(0) { $0 + $1.amount }
            }
            .onChange(of: currentPeriodExpenses) {
                totalSpent = currentPeriodExpenses.reduce(0) { $0 + $1.amount }
            }
        }
    }
    
    private var cardPreviewSection: some View {
        CardView(card: card)
    }
    
    private var billingInfoSection: some View {
        VStack(alignment: .leading, spacing: Constants.UI.mediumSpacing) {
            Text("Información de Facturación")
                .font(.headline)
            
            VStack(spacing: Constants.UI.smallSpacing) {
                InfoRow(label: "Período Actual", value: billingPeriodText)
                InfoRow(label: "Próximo Corte", value: nextClosingDateText)
                InfoRow(label: "Próximo Pago", value: card.nextPaymentDue.mediumDateString())
                InfoRow(label: "Días para Pago", value: "\(daysUntilPayment) días")
            }
        }
        .cardStyle()
    }
    
    private var currentPeriodSection: some View {
        VStack(alignment: .leading, spacing: Constants.UI.mediumSpacing) {
            Text("Período Actual")
                .font(.headline)
            
            VStack(spacing: Constants.UI.smallSpacing) {
                InfoRow(label: "Total Gastado", value: totalSpent.currencyString())
                InfoRow(label: "Número de Gastos", value: "\(currentPeriodExpenses.count)")
                
                if !currentPeriodExpenses.isEmpty {
                    InfoRow(label: "Gasto Promedio", value: (totalSpent / Double(currentPeriodExpenses.count)).currencyString())
                }
            }
        }
        .cardStyle()
    }
    
    private var expensesListSection: some View {
        VStack(alignment: .leading, spacing: Constants.UI.mediumSpacing) {
            HStack {
                Text("Gastos del Período")
                    .font(.headline)
                
                Spacer()
                
                if !currentPeriodExpenses.isEmpty {
                    Text("\(currentPeriodExpenses.count) gastos")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if currentPeriodExpenses.isEmpty {
                Text("No hay gastos en este período")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 40)
            } else {
                LazyVStack(spacing: Constants.UI.smallSpacing) {
                    ForEach(currentPeriodExpenses) { expense in
                        ExpenseRow(expense: expense)
                            .padding(.vertical, 4)
                        
                        if expense.id != currentPeriodExpenses.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
        .cardStyle()
    }
    
    private var billingPeriodText: String {
        let period = card.currentBillingPeriod
        return "\(period.start.shortDateString()) - \(period.end.shortDateString())"
    }
    
    private var nextClosingDateText: String {
        let calendar = Calendar.current
        let today = Date()
        let currentMonth = calendar.component(.month, from: today)
        let currentYear = calendar.component(.year, from: today)
        let currentDay = calendar.component(.day, from: today)
        
        if currentDay > card.closingDay {
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: today)!
            let nextClosing = calendar.date(from: DateComponents(
                year: calendar.component(.year, from: nextMonth),
                month: calendar.component(.month, from: nextMonth),
                day: card.closingDay
            ))!
            return nextClosing.mediumDateString()
        } else {
            let currentClosing = calendar.date(from: DateComponents(
                year: currentYear,
                month: currentMonth,
                day: card.closingDay
            ))!
            return currentClosing.mediumDateString()
        }
    }
    
    private var daysUntilPayment: Int {
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: Date(), to: card.nextPaymentDue).day ?? 0
    }
    
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.body)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .fontWeight(.medium)
        }
    }
}