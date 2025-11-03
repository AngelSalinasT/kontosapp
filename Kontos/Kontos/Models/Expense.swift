//
//  Expense.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@Model
final class Expense {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String
    var amount: Double
    var category: String
    var date: Date
    @Relationship var card: Card
    
    init(title: String, amount: Double, category: String, date: Date, card: Card) {
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
        self.card = card
    }
}

extension Expense {
    static let defaultCategories = [
        "Alimentación",
        "Transporte",
        "Entretenimiento",
        "Salud",
        "Compras",
        "Servicios",
        "Educación",
        "Hogar",
        "Otros"
    ]
}