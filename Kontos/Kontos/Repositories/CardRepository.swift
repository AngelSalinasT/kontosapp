//
//  CardRepository.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@MainActor
class CardRepository: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAll() -> [Card] {
        let descriptor = FetchDescriptor<Card>(sortBy: [SortDescriptor(\.name)])
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching cards: \(error)")
            return []
        }
    }
    
    func save(_ card: Card) {
        modelContext.insert(card)
        do {
            try modelContext.save()
        } catch {
            print("Error saving card: \(error)")
        }
    }
    
    func update(_ card: Card) {
        do {
            try modelContext.save()
        } catch {
            print("Error updating card: \(error)")
        }
    }
    
    func delete(_ card: Card) {
        modelContext.delete(card)
        do {
            try modelContext.save()
        } catch {
            print("Error deleting card: \(error)")
        }
    }
    
    func fetchCard(by id: UUID) -> Card? {
        let predicate = #Predicate<Card> { $0.id == id }
        let descriptor = FetchDescriptor<Card>(predicate: predicate)
        do {
            return try modelContext.fetch(descriptor).first
        } catch {
            print("Error fetching card by ID: \(error)")
            return nil
        }
    }
}