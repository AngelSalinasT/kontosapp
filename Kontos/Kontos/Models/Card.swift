//
//  Card.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftData

@Model
final class Card {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String
    var issuer: String?
    var closingDay: Int
    var paymentDueDay: Int
    var colorHex: String?
    @Relationship(deleteRule: .cascade) var expenses: [Expense] = []
    
    init(name: String, issuer: String? = nil, closingDay: Int, paymentDueDay: Int, colorHex: String? = nil) {
        self.name = name
        self.issuer = issuer
        self.closingDay = closingDay
        self.paymentDueDay = paymentDueDay
        self.colorHex = colorHex
    }
    
    var currentBillingPeriod: (start: Date, end: Date) {
        let today = Date()
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: today)
        let currentYear = calendar.component(.year, from: today)
        let currentDay = calendar.component(.day, from: today)
        
        if currentDay > closingDay {
            let periodStart = calendar.date(from: DateComponents(year: currentYear, month: currentMonth, day: closingDay + 1))!
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: periodStart)!
            let periodEnd = calendar.date(from: DateComponents(year: calendar.component(.year, from: nextMonth), month: calendar.component(.month, from: nextMonth), day: closingDay))!
            return (start: periodStart, end: periodEnd)
        } else {
            let previousMonth = calendar.date(byAdding: .month, value: -1, to: today)!
            let periodStart = calendar.date(from: DateComponents(year: calendar.component(.year, from: previousMonth), month: calendar.component(.month, from: previousMonth), day: closingDay + 1))!
            let periodEnd = calendar.date(from: DateComponents(year: currentYear, month: currentMonth, day: closingDay))!
            return (start: periodStart, end: periodEnd)
        }
    }
    
    var nextPaymentDue: Date {
        let today = Date()
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: today)
        let currentYear = calendar.component(.year, from: today)
        let currentDay = calendar.component(.day, from: today)
        
        if currentDay <= paymentDueDay {
            return calendar.date(from: DateComponents(year: currentYear, month: currentMonth, day: paymentDueDay))!
        } else {
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: today)!
            return calendar.date(from: DateComponents(year: calendar.component(.year, from: nextMonth), month: calendar.component(.month, from: nextMonth), day: paymentDueDay))!
        }
    }
}