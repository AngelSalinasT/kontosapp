//
//  AnalyticsTests.swift
//  KontosTests
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Testing
import Foundation
import SwiftData
@testable import Kontos

struct AnalyticsTests {
    
    @Test("Monthly KPIs calculation")
    func testMonthlyKPIsCalculation() async throws {
        // Create an in-memory model container for testing
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: [Card.self, Expense.self, Income.self, Budget.self], configurations: [config])
        let context = container.mainContext
        
        // Create test data
        let testCard = Card(name: "Test Card", closingDay: 15, paymentDueDay: 5)
        let testBudget = Budget(monthlyLimit: 10000.0)
        
        context.insert(testCard)
        context.insert(testBudget)
        
        let currentMonth = Date().startOfMonth
        let testExpenses = [
            Expense(title: "Expense 1", amount: 1000.0, category: "Alimentación", date: currentMonth, card: testCard),
            Expense(title: "Expense 2", amount: 500.0, category: "Transporte", date: currentMonth, card: testCard),
            Expense(title: "Expense 3", amount: 750.0, category: "Alimentación", date: currentMonth, card: testCard)
        ]
        
        let testIncomes = [
            Income(title: "Salary", amount: 5000.0, date: currentMonth, kind: .fixed),
            Income(title: "Freelance", amount: 2000.0, date: currentMonth, kind: .variable)
        ]
        
        for expense in testExpenses {
            context.insert(expense)
        }
        
        for income in testIncomes {
            context.insert(income)
        }
        
        try context.save()
        
        // Test analytics service
        await MainActor.run {
            let analyticsService = AnalyticsService(modelContext: context)
            let kpis = analyticsService.getMonthlyKPIs(for: currentMonth)
            
            // Test calculations
            #expect(kpis.totalSpent == 2250.0) // 1000 + 500 + 750
            #expect(kpis.totalIncome == 7000.0) // 5000 + 2000
            #expect(kpis.monthlyLimit == 10000.0)
            #expect(kpis.budgetUsedPercentage == 22.5) // (2250 / 10000) * 100
            #expect(kpis.remainingBudget == 7750.0) // 10000 - 2250
            
            // Test category totals
            #expect(kpis.totalsByCategory["Alimentación"] == 1750.0) // 1000 + 750
            #expect(kpis.totalsByCategory["Transporte"] == 500.0)
        }
    }
    
    @Test("Category spending aggregation")
    func testCategorySpendingAggregation() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: [Card.self, Expense.self, Income.self, Budget.self], configurations: [config])
        let context = container.mainContext
        
        let testCard = Card(name: "Test Card", closingDay: 15, paymentDueDay: 5)
        context.insert(testCard)
        
        let currentMonth = Date().startOfMonth
        let testExpenses = [
            Expense(title: "Grocery 1", amount: 500.0, category: "Alimentación", date: currentMonth, card: testCard),
            Expense(title: "Grocery 2", amount: 300.0, category: "Alimentación", date: currentMonth, card: testCard),
            Expense(title: "Gas", amount: 200.0, category: "Transporte", date: currentMonth, card: testCard),
            Expense(title: "Movie", amount: 150.0, category: "Entretenimiento", date: currentMonth, card: testCard)
        ]
        
        for expense in testExpenses {
            context.insert(expense)
        }
        
        try context.save()
        
        await MainActor.run {
            let analyticsService = AnalyticsService(modelContext: context)
            let categoryData = analyticsService.getCategorySpending(for: currentMonth)
            
            // Should be sorted by amount (highest first)
            #expect(categoryData.count == 3)
            #expect(categoryData[0].category == "Alimentación")
            #expect(categoryData[0].amount == 800.0) // 500 + 300
            #expect(categoryData[1].category == "Transporte")
            #expect(categoryData[1].amount == 200.0)
            #expect(categoryData[2].category == "Entretenimiento")
            #expect(categoryData[2].amount == 150.0)
        }
    }
    
    @Test("Daily spending trend calculation")
    func testDailySpendingTrend() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: [Card.self, Expense.self, Income.self, Budget.self], configurations: [config])
        let context = container.mainContext
        
        let testCard = Card(name: "Test Card", closingDay: 15, paymentDueDay: 5)
        context.insert(testCard)
        
        let calendar = Calendar.current
        let currentMonth = Date().startOfMonth
        
        let day1 = currentMonth
        let day2 = calendar.date(byAdding: .day, value: 1, to: currentMonth)!
        let day3 = calendar.date(byAdding: .day, value: 2, to: currentMonth)!
        
        let testExpenses = [
            Expense(title: "Expense Day 1", amount: 100.0, category: "Alimentación", date: day1, card: testCard),
            Expense(title: "Expense Day 2a", amount: 200.0, category: "Transporte", date: day2, card: testCard),
            Expense(title: "Expense Day 2b", amount: 150.0, category: "Alimentación", date: day2, card: testCard),
            Expense(title: "Expense Day 3", amount: 300.0, category: "Entretenimiento", date: day3, card: testCard)
        ]
        
        for expense in testExpenses {
            context.insert(expense)
        }
        
        try context.save()
        
        await MainActor.run {
            let analyticsService = AnalyticsService(modelContext: context)
            let dailyTrend = analyticsService.getDailyTrend(for: currentMonth)
            
            // Check that we have data for the entire month
            #expect(dailyTrend.count > 25) // At least 25 days in any month
            
            // Check specific days
            let day1Data = dailyTrend.first { calendar.isDate($0.date, inSameDayAs: day1) }
            let day2Data = dailyTrend.first { calendar.isDate($0.date, inSameDayAs: day2) }
            let day3Data = dailyTrend.first { calendar.isDate($0.date, inSameDayAs: day3) }
            
            #expect(day1Data?.dailyAmount == 100.0)
            #expect(day1Data?.cumulativeAmount == 100.0)
            
            #expect(day2Data?.dailyAmount == 350.0) // 200 + 150
            #expect(day2Data?.cumulativeAmount == 450.0) // 100 + 350
            
            #expect(day3Data?.dailyAmount == 300.0)
            #expect(day3Data?.cumulativeAmount == 750.0) // 450 + 300
        }
    }
}