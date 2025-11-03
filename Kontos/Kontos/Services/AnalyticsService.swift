//
//  AnalyticsService.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@MainActor
class AnalyticsService: ObservableObject {
    private let modelContext: ModelContext
    private let expenseRepository: ExpenseRepository
    private let incomeRepository: IncomeRepository
    private let budgetRepository: BudgetRepository
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.expenseRepository = ExpenseRepository(ctx: modelContext)
        self.incomeRepository = IncomeRepository(modelContext: modelContext)
        self.budgetRepository = BudgetRepository(modelContext: modelContext)
    }
    
    func getMonthlyKPIs(for month: Date = Date()) -> MonthlyKPIs {
        let totalSpent = expenseRepository.totalSpent(in: month)
        let totalIncome = incomeRepository.totalIncome(in: month)
        let currentBudget = budgetRepository.getCurrentOrDefault()
        let budgetUsedPercentage = (totalSpent / currentBudget.monthlyLimit) * 100
        let remainingBudget = max(0, currentBudget.monthlyLimit - totalSpent)
        
        let totalsByCategory = expenseRepository.totalByCategory(in: month)
        let totalsByCardID = expenseRepository.totalByCardID(in: month)
        
        return MonthlyKPIs(
            totalSpent: totalSpent,
            totalIncome: totalIncome,
            budgetUsedPercentage: budgetUsedPercentage,
            remainingBudget: remainingBudget,
            monthlyLimit: currentBudget.monthlyLimit,
            totalsByCategory: totalsByCategory,
            totalsByCardID: totalsByCardID,
            month: month
        )
    }
    
    func getDailyTrend(for month: Date = Date()) -> [DailySpendingData] {
        let expenses = expenseRepository.fetchExpenses(for: month)
        let calendar = Calendar.current
        let monthInterval = calendar.dateInterval(of: .month, for: month)!
        
        var dailySpending: [Date: Double] = [:]
        
        for expense in expenses {
            let day = calendar.startOfDay(for: expense.date)
            dailySpending[day, default: 0] += expense.amount
        }
        
        var result: [DailySpendingData] = []
        var cumulativeTotal: Double = 0
        
        var currentDate = monthInterval.start
        while currentDate < monthInterval.end {
            let daySpending = dailySpending[currentDate] ?? 0
            cumulativeTotal += daySpending
            
            result.append(DailySpendingData(
                date: currentDate,
                dailyAmount: daySpending,
                cumulativeAmount: cumulativeTotal
            ))
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return result
    }
    
    func getCategorySpending(for month: Date = Date()) -> [CategorySpendingData] {
        let totalsByCategory = expenseRepository.totalByCategory(in: month)
        return totalsByCategory.map { category, amount in
            CategorySpendingData(category: category, amount: amount)
        }.sorted { $0.amount > $1.amount }
    }
    
    func getCardSpending(for month: Date = Date()) -> [CardSpendingData] {
        let cardRepository = CardRepository(modelContext: self.modelContext)
        let totalsByCardID = expenseRepository.totalByCardID(in: month)
        
        return totalsByCardID.compactMap { cardID, amount in
            guard let card = cardRepository.fetchCard(by: cardID) else { return nil }
            return CardSpendingData(card: card, amount: amount)
        }.sorted { $0.amount > $1.amount }
    }
    
    func getUpcomingPayments() -> [UpcomingPayment] {
        let cardRepository = CardRepository(modelContext: self.modelContext)
        let cards = cardRepository.fetchAll()
        
        return cards.compactMap { card in
            let nextPaymentDue = card.nextPaymentDue
            let daysUntilPayment = Calendar.current.dateComponents([.day], from: Date(), to: nextPaymentDue).day ?? 0
            
            guard daysUntilPayment >= 0 && daysUntilPayment <= 30 else { return nil }
            
            let currentPeriodExpenses = expenseRepository.fetchExpenses(for: card, in: Date())
            let totalAmount = currentPeriodExpenses.reduce(0) { $0 + $1.amount }
            
            return UpcomingPayment(
                card: card,
                dueDate: nextPaymentDue,
                amount: totalAmount,
                daysUntilDue: daysUntilPayment
            )
        }.sorted { $0.daysUntilDue < $1.daysUntilDue }
    }
}

struct MonthlyKPIs {
    let totalSpent: Double
    let totalIncome: Double
    let budgetUsedPercentage: Double
    let remainingBudget: Double
    let monthlyLimit: Double
    let totalsByCategory: [String: Double]
    let totalsByCardID: [UUID: Double]
    let month: Date
}

struct DailySpendingData: Identifiable {
    let id = UUID()
    let date: Date
    let dailyAmount: Double
    let cumulativeAmount: Double
}

struct CategorySpendingData: Identifiable {
    let id = UUID()
    let category: String
    let amount: Double
}

struct CardSpendingData: Identifiable {
    let id = UUID()
    let card: Card
    let amount: Double
}

struct UpcomingPayment: Identifiable {
    let id = UUID()
    let card: Card
    let dueDate: Date
    let amount: Double
    let daysUntilDue: Int
}