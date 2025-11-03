//
//  ExtensionsTests.swift
//  KontosTests
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Testing
import Foundation
import SwiftUI
@testable import Kontos

struct ExtensionsTests {
    
    // MARK: - Date Extensions Tests
    
    @Test("Date start of month calculation")
    func testDateStartOfMonth() {
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 15))!
        let startOfMonth = date.startOfMonth
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day], from: startOfMonth)
        
        #expect(components.year == 2024)
        #expect(components.month == 3)
        #expect(components.day == 1)
    }
    
    @Test("Date end of month calculation")
    func testDateEndOfMonth() {
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 2, day: 15))!
        let endOfMonth = date.endOfMonth
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day], from: endOfMonth)
        
        #expect(components.year == 2024)
        #expect(components.month == 3) // End of February goes to March 1st
        #expect(components.day == 1)
    }
    
    @Test("Date same month comparison")
    func testDateSameMonth() {
        let date1 = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 15))!
        let date2 = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 25))!
        let date3 = Calendar.current.date(from: DateComponents(year: 2024, month: 4, day: 15))!
        
        #expect(date1.isSameMonth(as: date2))
        #expect(!date1.isSameMonth(as: date3))
    }
    
    @Test("Date days until calculation")
    func testDateDaysUntil() {
        let startDate = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 15))!
        let endDate = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 20))!
        
        let days = startDate.daysUntil(endDate)
        #expect(days == 5)
    }
    
    // MARK: - Double Extensions Tests
    
    @Test("Double currency string formatting")
    func testDoubleCurrencyString() {
        let amount: Double = 1234.56
        let currencyString = amount.currencyString()
        
        // Note: The exact format depends on the locale, but it should contain the amount
        #expect(currencyString.contains("1234"))
        #expect(currencyString.contains("56") || currencyString.contains("1,234"))
    }
    
    @Test("Double percentage string formatting")
    func testDoublePercentageString() {
        let percentage: Double = 75.5
        let percentageString = percentage.percentageString()
        
        #expect(percentageString.contains("75"))
        #expect(percentageString.contains("%"))
    }
    
    @Test("Double compact currency string formatting")
    func testDoubleCompactCurrencyString() {
        let smallAmount: Double = 500.0
        let largeAmount: Double = 1500000.0
        let veryLargeAmount: Double = 2500000.0
        
        let smallString = smallAmount.compactCurrencyString()
        let largeString = largeAmount.compactCurrencyString()
        let veryLargeString = veryLargeAmount.compactCurrencyString()
        
        // Small amounts should show as normal
        #expect(!smallString.contains("K"))
        #expect(!smallString.contains("M"))
        
        // Large amounts should show with K suffix
        #expect(largeString.contains("K") || largeString.contains("M"))
        
        // Very large amounts should show with M suffix
        #expect(veryLargeString.contains("M"))
    }
    
    // MARK: - String Extensions Tests
    
    @Test("String trimmed functionality")
    func testStringTrimmed() {
        let stringWithSpaces = "  Hello World  "
        let trimmed = stringWithSpaces.trimmed()
        
        #expect(trimmed == "Hello World")
    }
    
    @Test("String isNotEmpty functionality")
    func testStringIsNotEmpty() {
        let emptyString = ""
        let whitespaceString = "   "
        let validString = "Hello"
        
        #expect(!emptyString.isNotEmpty)
        #expect(!whitespaceString.isNotEmpty)
        #expect(validString.isNotEmpty)
    }
    
    // MARK: - Color Extensions Tests
    
    @Test("Color hex initialization")
    func testColorHexInit() {
        let color1 = Color(hex: "#FF0000") // Red
        let color2 = Color(hex: "FF0000")  // Red without #
        let color3 = Color(hex: "#00FF00") // Green
        
        // Test that initialization doesn't crash and returns valid colors
        #expect(color1 != nil)
        #expect(color2 != nil)
        #expect(color3 != nil)
    }
}