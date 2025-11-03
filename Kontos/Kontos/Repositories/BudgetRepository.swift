//
//  BudgetRepository.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@MainActor
class BudgetRepository: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchCurrent() -> Budget? {
        let descriptor = FetchDescriptor<Budget>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        do {
            return try modelContext.fetch(descriptor).first
        } catch {
            print("Error fetching current budget: \(error)")
            return nil
        }
    }
    
    func fetchAll() -> [Budget] {
        let descriptor = FetchDescriptor<Budget>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching budgets: \(error)")
            return []
        }
    }
    
    func save(_ budget: Budget) {
        modelContext.insert(budget)
        do {
            try modelContext.save()
        } catch {
            print("Error saving budget: \(error)")
        }
    }
    
    func update(_ budget: Budget) {
        do {
            try modelContext.save()
        } catch {
            print("Error updating budget: \(error)")
        }
    }
    
    func delete(_ budget: Budget) {
        modelContext.delete(budget)
        do {
            try modelContext.save()
        } catch {
            print("Error deleting budget: \(error)")
        }
    }
    
    func getCurrentOrDefault() -> Budget {
        if let current = fetchCurrent() {
            return current
        } else {
            let defaultBudget = Budget(monthlyLimit: 10000.0)
            save(defaultBudget)
            return defaultBudget
        }
    }
}