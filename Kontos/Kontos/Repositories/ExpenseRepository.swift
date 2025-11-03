//
//  ExpenseRepository.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@MainActor
final class ExpenseRepository {
    private let ctx: ModelContext
    init(ctx: ModelContext) { self.ctx = ctx }

    // 1) API principal: con DateInterval
    func expenses(in interval: DateInterval,
                  cardID: UUID? = nil,
                  category: String? = nil) throws -> [Expense] {

        let start = interval.start
        let end   = interval.end

        let predicate: Predicate<Expense>
        switch (cardID, category) {
        case let (.some(cid), .some(cat)):
            predicate = #Predicate { e in
                e.date >= start && e.date < end && e.card.id == cid && e.category == cat
            }
        case let (.some(cid), .none):
            predicate = #Predicate { e in
                e.date >= start && e.date < end && e.card.id == cid
            }
        case let (.none, .some(cat)):
            predicate = #Predicate { e in
                e.date >= start && e.date < end && e.category == cat
            }
        default:
            predicate = #Predicate { e in
                e.date >= start && e.date < end
            }
        }

        let desc = FetchDescriptor<Expense>(
            predicate: predicate,
            sortBy: [SortDescriptor(\Expense.date, order: .reverse)]
        )
        return try ctx.fetch(desc)
    }

    // 2) Overload de conveniencia: con start/end (evita la tupla)
    func expenses(start: Date, end: Date,
                  cardID: UUID? = nil,
                  category: String? = nil) throws -> [Expense] {
        try expenses(in: DateInterval(start: start, end: end),
                     cardID: cardID, category: category)
    }

    // 3) Por mes
    func expenses(forMonth dateInMonth: Date,
                  cardID: UUID? = nil,
                  category: String? = nil) throws -> [Expense] {
        guard let interval = Calendar.current.dateInterval(of: .month, for: dateInMonth) else { return [] }
        return try expenses(in: interval, cardID: cardID, category: category)
    }

    func total(in interval: DateInterval, cardID: UUID? = nil) throws -> Double {
        try expenses(in: interval, cardID: cardID).reduce(0) { $0 + $1.amount }
    }

    // Legacy methods for backward compatibility
    func fetchAll() -> [Expense] {
        let descriptor = FetchDescriptor<Expense>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        do {
            return try ctx.fetch(descriptor)
        } catch {
            print("Error fetching expenses: \(error)")
            return []
        }
    }
    
    func fetchExpenses(for month: Date) -> [Expense] {
        do {
            return try expenses(forMonth: month)
        } catch {
            print("Error fetching expenses for month: \(error)")
            return []
        }
    }
    
    func fetchExpenses(for card: Card, in month: Date) -> [Expense] {
        let billingPeriod = card.currentBillingPeriod
        do {
            return try expenses(in: DateInterval(start: billingPeriod.start, end: billingPeriod.end), cardID: card.id)
        } catch {
            print("Error fetching expenses for card: \(error)")
            return []
        }
    }
    
    func fetchExpenses(by category: String, in month: Date) -> [Expense] {
        do {
            return try expenses(forMonth: month, category: category)
        } catch {
            print("Error fetching expenses by category: \(error)")
            return []
        }
    }
    
    func save(_ expense: Expense) {
        ctx.insert(expense)
        do {
            try ctx.save()
        } catch {
            print("Error saving expense: \(error)")
        }
    }
    
    func update(_ expense: Expense) {
        do {
            try ctx.save()
        } catch {
            print("Error updating expense: \(error)")
        }
    }
    
    func delete(_ expense: Expense) {
        ctx.delete(expense)
        do {
            try ctx.save()
        } catch {
            print("Error deleting expense: \(error)")
        }
    }
    
    func totalSpent(in month: Date) -> Double {
        do {
            guard let interval = Calendar.current.dateInterval(of: .month, for: month) else { return 0 }
            return try total(in: interval)
        } catch {
            print("Error calculating total spent: \(error)")
            return 0
        }
    }
    
    func totalByCategory(in month: Date) -> [String: Double] {
        let expenses = fetchExpenses(for: month)
        return Dictionary(grouping: expenses, by: \.category)
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
    }
    
    func totalByCardID(in month: Date) -> [UUID: Double] {
        let expenses = fetchExpenses(for: month)
        return Dictionary(grouping: expenses, by: { $0.card.id })
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
    }
    
    func totalByCard(in month: Date) -> [Card: Double] {
        let expenses = fetchExpenses(for: month)
        return Dictionary(grouping: expenses, by: \.card)
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
    }
}