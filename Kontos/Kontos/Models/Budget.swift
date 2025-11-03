//
//  Budget.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@Model
final class Budget {
    @Attribute(.unique) var id: UUID = UUID()
    var monthlyLimit: Double
    var createdAt: Date = Date.now
    
    init(monthlyLimit: Double) {
        self.monthlyLimit = monthlyLimit
    }
}