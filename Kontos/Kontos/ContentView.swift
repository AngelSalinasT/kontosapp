//
//  ContentView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Image(systemName: "chart.pie.fill")
                    Text("Dashboard")
                }
                .tag(0)
            
            ExpensesView()
                .tabItem {
                    Image(systemName: "creditcard.fill")
                    Text("Gastos")
                }
                .tag(1)
            
            CardsView()
                .tabItem {
                    Image(systemName: "wallet.pass.fill")
                    Text("Tarjetas")
                }
                .tag(2)
        }
        .tint(.accentColor)
        .onAppear {
            setupDemoDataIfNeeded()
        }
    }
    
    private func setupDemoDataIfNeeded() {
        #if DEBUG
        if !UserDefaults.standard.bool(forKey: Constants.UserDefaults.isDemoDataSeeded) {
            DemoDataSeeder.seedData(in: modelContext)
            UserDefaults.standard.set(true, forKey: Constants.UserDefaults.isDemoDataSeeded)
        }
        #endif
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Card.self, Expense.self, Income.self, Budget.self], inMemory: true)
}