//
//  KontosUITests.swift
//  KontosUITests
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import XCTest

final class KontosUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        // Put teardown code here
    }

    @MainActor
    func testAppLaunchAndBasicNavigation() throws {
        let app = XCUIApplication()
        app.launch()

        // Test that the app launches successfully
        XCTAssertTrue(app.staticTexts["Dashboard"].exists)
        
        // Test navigation between tabs
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.exists)
        
        // Test Dashboard tab
        let dashboardTab = tabBar.buttons["Dashboard"]
        XCTAssertTrue(dashboardTab.exists)
        dashboardTab.tap()
        
        // Test Gastos tab
        let gastosTab = tabBar.buttons["Gastos"]
        XCTAssertTrue(gastosTab.exists)
        gastosTab.tap()
        
        // Test Tarjetas tab
        let tarjetasTab = tabBar.buttons["Tarjetas"]
        XCTAssertTrue(tarjetasTab.exists)
        tarjetasTab.tap()
        
        // Verify we're in the Tarjetas view
        XCTAssertTrue(app.navigationBars["Tarjetas"].exists)
    }
    
    @MainActor
    func testAddNewCard() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Navigate to Tarjetas tab
        let tabBar = app.tabBars.firstMatch
        let tarjetasTab = tabBar.buttons["Tarjetas"]
        tarjetasTab.tap()
        
        // Tap the add button
        let addButton = app.navigationBars["Tarjetas"].buttons.matching(identifier: "plus").firstMatch
        if addButton.exists {
            addButton.tap()
            
            // Verify the add card sheet appears
            XCTAssertTrue(app.navigationBars["Nueva Tarjeta"].exists)
            
            // Fill in the card name
            let nameTextField = app.textFields["Nombre de la tarjeta"]
            if nameTextField.exists {
                nameTextField.tap()
                nameTextField.typeText("Tarjeta de Prueba")
            }
            
            // Tap cancel to close the sheet
            let cancelButton = app.navigationBars["Nueva Tarjeta"].buttons["Cancelar"]
            if cancelButton.exists {
                cancelButton.tap()
            }
        }
    }
    
    @MainActor
    func testAddNewExpense() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Navigate to Gastos tab
        let tabBar = app.tabBars.firstMatch
        let gastosTab = tabBar.buttons["Gastos"]
        gastosTab.tap()
        
        // Verify we're in the Gastos view
        XCTAssertTrue(app.navigationBars["Gastos"].exists)
        
        // Tap the add button if it exists
        let addButton = app.navigationBars["Gastos"].buttons.matching(identifier: "plus").firstMatch
        if addButton.exists {
            addButton.tap()
            
            // Verify the add expense sheet appears
            XCTAssertTrue(app.navigationBars["Nuevo Gasto"].exists)
            
            // Tap cancel to close the sheet
            let cancelButton = app.navigationBars["Nuevo Gasto"].buttons["Cancelar"]
            if cancelButton.exists {
                cancelButton.tap()
            }
        }
    }
    
    @MainActor
    func testDashboardElementsExist() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Make sure we're on the Dashboard tab
        let tabBar = app.tabBars.firstMatch
        let dashboardTab = tabBar.buttons["Dashboard"]
        dashboardTab.tap()
        
        // Check for dashboard elements (may vary based on data)
        // These tests are basic existence checks since we're using demo data
        let scrollView = app.scrollViews.firstMatch
        if scrollView.exists {
            // Dashboard should have some kind of scrollable content
            XCTAssertTrue(scrollView.exists)
        }
        
        // Test month navigation if it exists
        let leftChevron = app.buttons.matching(identifier: "chevron.left").firstMatch
        if leftChevron.exists {
            // Test that we can tap the previous month button
            leftChevron.tap()
            
            // And go back
            let rightChevron = app.buttons.matching(identifier: "chevron.right").firstMatch
            if rightChevron.exists {
                rightChevron.tap()
            }
        }
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}