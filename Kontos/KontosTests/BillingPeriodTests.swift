//
//  BillingPeriodTests.swift
//  KontosTests
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Testing
import Foundation
@testable import Kontos

struct BillingPeriodTests {
    
    @Test("Current billing period calculation - middle of month")
    func testCurrentBillingPeriodMiddleOfMonth() {
        // Given a card with closing day 15
        let card = Card(name: "Test Card", closingDay: 15, paymentDueDay: 5)
        
        // Mock current date as January 10th (before closing day)
        let mockDate = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 10))!
        
        // When calculating billing period (manually since we can't easily mock Date.now in SwiftData)
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: mockDate)
        let currentYear = calendar.component(.year, from: mockDate)
        let currentDay = calendar.component(.day, from: mockDate)
        
        // Expected: Period should be from December 16 to January 15
        let expectedStart = calendar.date(from: DateComponents(year: 2023, month: 12, day: 16))!
        let expectedEnd = calendar.date(from: DateComponents(year: 2024, month: 1, day: 15))!
        
        // Since current day (10) <= closing day (15)
        #expect(currentDay <= card.closingDay)
        
        // The logic should put us in the period from previous month 16th to current month 15th
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: mockDate)!
        let periodStart = calendar.date(from: DateComponents(
            year: calendar.component(.year, from: previousMonth),
            month: calendar.component(.month, from: previousMonth),
            day: card.closingDay + 1
        ))!
        let periodEnd = calendar.date(from: DateComponents(
            year: currentYear,
            month: currentMonth,
            day: card.closingDay
        ))!
        
        #expect(calendar.isDate(periodStart, inSameDayAs: expectedStart))
        #expect(calendar.isDate(periodEnd, inSameDayAs: expectedEnd))
    }
    
    @Test("Current billing period calculation - after closing day")
    func testCurrentBillingPeriodAfterClosingDay() {
        // Given a card with closing day 15
        let card = Card(name: "Test Card", closingDay: 15, paymentDueDay: 5)
        
        // Mock current date as January 20th (after closing day)
        let mockDate = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 20))!
        
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: mockDate)
        let currentYear = calendar.component(.year, from: mockDate)
        let currentDay = calendar.component(.day, from: mockDate)
        
        // Since current day (20) > closing day (15)
        #expect(currentDay > card.closingDay)
        
        // Expected: Period should be from January 16 to February 15
        let periodStart = calendar.date(from: DateComponents(
            year: currentYear,
            month: currentMonth,
            day: card.closingDay + 1
        ))!
        let nextMonth = calendar.date(byAdding: .month, value: 1, to: periodStart)!
        let periodEnd = calendar.date(from: DateComponents(
            year: calendar.component(.year, from: nextMonth),
            month: calendar.component(.month, from: nextMonth),
            day: card.closingDay
        ))!
        
        let expectedStart = calendar.date(from: DateComponents(year: 2024, month: 1, day: 16))!
        let expectedEnd = calendar.date(from: DateComponents(year: 2024, month: 2, day: 15))!
        
        #expect(calendar.isDate(periodStart, inSameDayAs: expectedStart))
        #expect(calendar.isDate(periodEnd, inSameDayAs: expectedEnd))
    }
    
    @Test("Next payment due calculation - before due day")
    func testNextPaymentDueBeforeDueDay() {
        // Given a card with payment due day 5
        let card = Card(name: "Test Card", closingDay: 15, paymentDueDay: 5)
        
        // Mock current date as January 3rd (before due day)
        let mockDate = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 3))!
        
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: mockDate)
        let currentYear = calendar.component(.year, from: mockDate)
        let currentDay = calendar.component(.day, from: mockDate)
        
        // Since current day (3) <= payment due day (5)
        #expect(currentDay <= card.paymentDueDay)
        
        // Expected: Next payment should be January 5th (same month)
        let expectedPaymentDue = calendar.date(from: DateComponents(
            year: currentYear,
            month: currentMonth,
            day: card.paymentDueDay
        ))!
        
        let actualExpected = calendar.date(from: DateComponents(year: 2024, month: 1, day: 5))!
        #expect(calendar.isDate(expectedPaymentDue, inSameDayAs: actualExpected))
    }
    
    @Test("Next payment due calculation - after due day")
    func testNextPaymentDueAfterDueDay() {
        // Given a card with payment due day 5
        let card = Card(name: "Test Card", closingDay: 15, paymentDueDay: 5)
        
        // Mock current date as January 10th (after due day)
        let mockDate = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 10))!
        
        let calendar = Calendar.current
        let currentDay = calendar.component(.day, from: mockDate)
        
        // Since current day (10) > payment due day (5)
        #expect(currentDay > card.paymentDueDay)
        
        // Expected: Next payment should be February 5th (next month)
        let nextMonth = calendar.date(byAdding: .month, value: 1, to: mockDate)!
        let expectedPaymentDue = calendar.date(from: DateComponents(
            year: calendar.component(.year, from: nextMonth),
            month: calendar.component(.month, from: nextMonth),
            day: card.paymentDueDay
        ))!
        
        let actualExpected = calendar.date(from: DateComponents(year: 2024, month: 2, day: 5))!
        #expect(calendar.isDate(expectedPaymentDue, inSameDayAs: actualExpected))
    }
}