//
//  Income.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@Model
final class Income {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String
    var amount: Double
    var date: Date
    var kind: Kind
    
    enum Kind: String, Codable, CaseIterable {
        case fixed = "fixed"
        case variable = "variable"
        
        var displayName: String {
            switch self {
            case .fixed:
                return "Fijo"
            case .variable:
                return "Variable"
            }
        }
    }
    
    init(title: String, amount: Double, date: Date, kind: Kind) {
        self.title = title
        self.amount = amount
        self.date = date
        self.kind = kind
    }
}