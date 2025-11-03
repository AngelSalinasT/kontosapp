//
//  DemoDataSeeder.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData
import SwiftUI

struct DemoDataSeeder {
    static func seedData(in modelContext: ModelContext) {
        print("🌱 Seeding demo data...")
        
        // Create demo cards
        let cards = createDemoCards(in: modelContext)
        
        // Create demo budget
        createDemoBudget(in: modelContext)
        
        // Create demo income
        createDemoIncome(in: modelContext)
        
        // Create demo expenses
        createDemoExpenses(for: cards, in: modelContext)
        
        // Save all changes
        do {
            try modelContext.save()
            print("✅ Demo data seeded successfully")
        } catch {
            print("❌ Error seeding demo data: \(error)")
        }
    }
    
    private static func createDemoCards(in modelContext: ModelContext) -> [Card] {
        let demoCards = [
            Card(
                name: "BBVA Oro",
                issuer: "BBVA Bancomer",
                closingDay: 15,
                paymentDueDay: 5,
                colorHex: "#0A84FF"
            ),
            Card(
                name: "American Express",
                issuer: "AMEX",
                closingDay: 28,
                paymentDueDay: 15,
                colorHex: "#FF375F"
            ),
            Card(
                name: "Santander Free",
                issuer: "Banco Santander",
                closingDay: 10,
                paymentDueDay: 25,
                colorHex: "#34C759"
            )
        ]
        
        for card in demoCards {
            modelContext.insert(card)
        }
        
        return demoCards
    }
    
    private static func createDemoBudget(in modelContext: ModelContext) {
        let budget = Budget(monthlyLimit: 25000.0)
        modelContext.insert(budget)
    }
    
    private static func createDemoIncome(in modelContext: ModelContext) {
        let currentMonth = Date().startOfMonth
        let calendar = Calendar.current
        
        let incomes = [
            Income(
                title: "Salario",
                amount: 35000.0,
                date: calendar.date(byAdding: .day, value: 1, to: currentMonth) ?? currentMonth,
                kind: .fixed
            ),
            Income(
                title: "Freelance",
                amount: 8000.0,
                date: calendar.date(byAdding: .day, value: 15, to: currentMonth) ?? currentMonth,
                kind: .variable
            ),
            Income(
                title: "Inversiones",
                amount: 2500.0,
                date: calendar.date(byAdding: .day, value: 20, to: currentMonth) ?? currentMonth,
                kind: .variable
            )
        ]
        
        for income in incomes {
            modelContext.insert(income)
        }
    }
    
    private static func createDemoExpenses(for cards: [Card], in modelContext: ModelContext) {
        let currentMonth = Date().startOfMonth
        let calendar = Calendar.current
        
        let demoExpenses: [(String, Double, String, Int)] = [
            // Week 1
            ("Supermercado Soriana", 1250.50, "Alimentación", 2),
            ("Uber", 180.00, "Transporte", 3),
            ("Netflix", 299.00, "Entretenimiento", 4),
            ("Farmacia Guadalajara", 450.00, "Salud", 5),
            
            // Week 2
            ("Restaurante", 850.00, "Alimentación", 8),
            ("Gasolina", 600.00, "Transporte", 9),
            ("Spotify", 115.00, "Entretenimiento", 10),
            ("Amazon", 1200.00, "Compras", 11),
            ("Consulta Médica", 800.00, "Salud", 12),
            
            // Week 3
            ("Costco", 2100.00, "Alimentación", 15),
            ("Metrobús", 50.00, "Transporte", 16),
            ("Cine", 320.00, "Entretenimiento", 17),
            ("Zara", 1500.00, "Compras", 18),
            ("CFE", 890.00, "Servicios", 19),
            
            // Week 4
            ("Starbucks", 180.00, "Alimentación", 22),
            ("Taxi", 220.00, "Transporte", 23),
            ("Steam", 600.00, "Entretenimiento", 24),
            ("Liverpool", 980.00, "Compras", 25),
            ("Telmex", 650.00, "Servicios", 26),
            
            // Recent days
            ("McDonald's", 150.00, "Alimentación", 28),
            ("Uber Eats", 280.00, "Alimentación", 29),
        ]
        
        for (index, expenseData) in demoExpenses.enumerated() {
            let card = cards[index % cards.count]
            let date = calendar.date(byAdding: .day, value: expenseData.3, to: currentMonth) ?? currentMonth
            
            let expense = Expense(
                title: expenseData.0,
                amount: expenseData.1,
                category: expenseData.2,
                date: date,
                card: card
            )
            
            modelContext.insert(expense)
        }
        
        // Add some expenses from previous month
        if let previousMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            let previousExpenses: [(String, Double, String, Int)] = [
                ("Supermercado", 1100.00, "Alimentación", 15),
                ("Restaurante", 750.00, "Alimentación", 20),
                ("Cine", 280.00, "Entretenimiento", 25),
                ("Uber", 150.00, "Transporte", 28),
            ]
            
            for (index, expenseData) in previousExpenses.enumerated() {
                let card = cards[index % cards.count]
                let date = calendar.date(byAdding: .day, value: expenseData.3, to: previousMonth) ?? previousMonth
                
                let expense = Expense(
                    title: expenseData.0,
                    amount: expenseData.1,
                    category: expenseData.2,
                    date: date,
                    card: card
                )
                
                modelContext.insert(expense)
            }
        }
    }
}