//
//  IncomeRepository.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@MainActor
class IncomeRepository: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAll() -> [Income] {
        let descriptor = FetchDescriptor<Income>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching income: \(error)")
            return []
        }
    }
    
    func fetchIncome(for month: Date) -> [Income] {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: month)?.start ?? month
        let endOfMonth = calendar.dateInterval(of: .month, for: month)?.end ?? month
        
        let predicate = #Predicate<Income> { income in
            income.date >= startOfMonth && income.date < endOfMonth
        }
        let descriptor = FetchDescriptor<Income>(predicate: predicate, sortBy: [SortDescriptor(\.date, order: .reverse)])
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching income for month: \(error)")
            return []
        }
    }
    
    func fetchIncome(by kind: Income.Kind, in month: Date) -> [Income] {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: month)?.start ?? month
        let endOfMonth = calendar.dateInterval(of: .month, for: month)?.end ?? month
        
        let predicate = #Predicate<Income> { income in
            income.kind == kind &&
            income.date >= startOfMonth && 
            income.date < endOfMonth
        }
        let descriptor = FetchDescriptor<Income>(predicate: predicate, sortBy: [SortDescriptor(\.date, order: .reverse)])
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching income by kind: \(error)")
            return []
        }
    }
    
    func save(_ income: Income) {
        modelContext.insert(income)
        do {
            try modelContext.save()
        } catch {
            print("Error saving income: \(error)")
        }
    }
    
    func update(_ income: Income) {
        do {
            try modelContext.save()
        } catch {
            print("Error updating income: \(error)")
        }
    }
    
    func delete(_ income: Income) {
        modelContext.delete(income)
        do {
            try modelContext.save()
        } catch {
            print("Error deleting income: \(error)")
        }
    }
    
    func totalIncome(in month: Date) -> Double {
        let incomes = fetchIncome(for: month)
        return incomes.reduce(0) { $0 + $1.amount }
    }
    
    func totalFixedIncome(in month: Date) -> Double {
        let fixedIncomes = fetchIncome(by: .fixed, in: month)
        return fixedIncomes.reduce(0) { $0 + $1.amount }
    }
    
    func totalVariableIncome(in month: Date) -> Double {
        let variableIncomes = fetchIncome(by: .variable, in: month)
        return variableIncomes.reduce(0) { $0 + $1.amount }
    }
}