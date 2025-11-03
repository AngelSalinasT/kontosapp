//
//  AddExpenseView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var cards: [Card]
    
    @State private var title = ""
    @State private var amount = ""
    @State private var selectedCategory = "Alimentación"
    @State private var selectedCardID: UUID?
    @State private var date = Date()
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    init() {
        _cards = Query(sort: [SortDescriptor(\.name)])
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Descripción del gasto", text: $title)
                    
                    TextField("Monto", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    Picker("Categoría", selection: $selectedCategory) {
                        ForEach(Expense.defaultCategories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    
                    Picker("Tarjeta", selection: $selectedCardID) {
                        Text("Selecciona una tarjeta")
                            .tag(Optional<UUID>.none)
                        
                        ForEach(cards) { card in
                            Text(card.name).tag(Optional(card.id))
                        }
                    }
                    
                    DatePicker("Fecha", selection: $date, displayedComponents: .date)
                }
            }
            .navigationTitle("Nuevo Gasto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveExpense()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
        .onAppear {
            selectedCardID = cards.first?.id
        }
        .alert("Error", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var isFormValid: Bool {
        !title.trimmed().isEmpty &&
        !amount.isEmpty &&
        Double(amount) != nil &&
        selectedCardID != nil
    }
    
    private func saveExpense() {
        guard let amountValue = Double(amount),
              let cardID = selectedCardID,
              let card = cards.first(where: { $0.id == cardID }) else {
            alertMessage = "Por favor verifica los datos ingresados"
            showingAlert = true
            return
        }
        
        guard amountValue > 0 else {
            alertMessage = "El monto debe ser mayor a cero"
            showingAlert = true
            return
        }
        
        let expense = Expense(
            title: title.trimmed(),
            amount: amountValue,
            category: selectedCategory,
            date: date,
            card: card
        )
        
        modelContext.insert(expense)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            alertMessage = "Error al guardar el gasto: \(error.localizedDescription)"
            showingAlert = true
        }
    }
}