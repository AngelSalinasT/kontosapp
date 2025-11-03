//
//  KontosTests.swift
//  KontosTests
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Testing
import Foundation
@testable import Kontos

struct KontosAppTests {
    
    @Test("App basic functionality")
    func testAppBasicFunctionality() {
        // Test that basic app constants are defined correctly
        #expect(Constants.UI.cornerRadius > 0)
        #expect(Constants.UI.cardPadding > 0)
        #expect(Constants.Limits.maxExpenseAmount > 0)
        #expect(Constants.Limits.maxCardNameLength > 0)
    }
    
    @Test("Expense categories are defined")
    func testExpenseCategories() {
        let categories = Expense.defaultCategories
        
        #expect(!categories.isEmpty)
        #expect(categories.contains("Alimentación"))
        #expect(categories.contains("Transporte"))
        #expect(categories.contains("Entretenimiento"))
    }
    
    @Test("Income kinds are properly defined")
    func testIncomeKinds() {
        let fixedKind = Income.Kind.fixed
        let variableKind = Income.Kind.variable
        
        #expect(fixedKind.displayName == "Fijo")
        #expect(variableKind.displayName == "Variable")
    }
    
    @Test("Card colors are available")
    func testCardColors() {
        let cardColors = Color.cardColors
        
        #expect(cardColors.count >= 5) // Should have at least 5 colors
        #expect(!cardColors.isEmpty)
    }
    
    @Test("Error types are properly defined")
    func testAppErrors() {
        let invalidAmountError = AppError.invalidAmount
        let saveFalledError = AppError.saveFailed
        
        #expect(invalidAmountError.errorDescription != nil)
        #expect(saveFalledError.errorDescription != nil)
        #expect(invalidAmountError.errorDescription?.contains("monto") == true)
    }
}
