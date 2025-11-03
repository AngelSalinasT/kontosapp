//
//  ExpensesView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import SwiftData

struct ExpensesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var expenses: [Expense]
    @Query private var cards: [Card]
    
    @State private var showingAddExpense = false
    @State private var selectedMonth = Date()
    @State private var selectedCategory: String?
    @State private var selectedCardID: UUID?
    @State private var searchText = ""
    
    init() {
        let currentDate = Date()
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.start ?? currentDate
        let endOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.end ?? currentDate
        
        let predicate = #Predicate<Expense> { expense in
            expense.date >= startOfMonth && expense.date < endOfMonth
        }
        
        _expenses = Query(
            filter: predicate,
            sort: [SortDescriptor(\.date, order: .reverse)]
        )
        
        _cards = Query(sort: [SortDescriptor(\.name)])
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                filtersSection
                
                List {
                    ForEach(filteredExpenses) { expense in
                        ExpenseRow(expense: expense)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteExpense(expense)
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                }
                            }
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Gastos")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddExpense = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView()
            }
        }
    }
    
    private var filtersSection: some View {
        VStack(spacing: Constants.UI.smallSpacing) {
            monthPickerSection
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Constants.UI.smallSpacing) {
                    filterChip(
                        title: "Todas",
                        isSelected: selectedCategory == nil && selectedCardID == nil
                    ) {
                        selectedCategory = nil
                        selectedCardID = nil
                    }
                    
                    ForEach(Expense.defaultCategories, id: \.self) { category in
                        filterChip(
                            title: category,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = selectedCategory == category ? nil : category
                            selectedCardID = nil
                        }
                    }
                    
                    ForEach(cards) { card in
                        filterChip(
                            title: card.name,
                            isSelected: selectedCardID == card.id
                        ) {
                            selectedCardID = selectedCardID == card.id ? nil : card.id
                            selectedCategory = nil
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, Constants.UI.smallSpacing)
        .background(.thickMaterial)
    }
    
    private var monthPickerSection: some View {
        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.accentColor)
            }
            
            Spacer()
            
            Text(selectedMonth.monthYearString())
                .font(.headline)
            
            Spacer()
            
            Button(action: nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(.accentColor)
            }
        }
        .padding(.horizontal)
    }
    
    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
    
    private var filteredExpenses: [Expense] {
        var filtered = expenses
        
        if let selectedCategory = selectedCategory {
            filtered = filtered.filter { $0.category == selectedCategory }
        }
        
        if let selectedCardID = selectedCardID {
            filtered = filtered.filter { $0.card.id == selectedCardID }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { expense in
                expense.title.localizedCaseInsensitiveContains(searchText) ||
                expense.category.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    private func deleteExpense(_ expense: Expense) {
        withAnimation {
            modelContext.delete(expense)
            try? modelContext.save()
        }
    }
    
    private func previousMonth() {
        selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
        updateQuery()
    }
    
    private func nextMonth() {
        selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
        updateQuery()
    }
    
    private func updateQuery() {
        // Note: SwiftData Query doesn't support dynamic predicates easily
        // In a real implementation, you might need to use FetchDescriptor manually
    }
}