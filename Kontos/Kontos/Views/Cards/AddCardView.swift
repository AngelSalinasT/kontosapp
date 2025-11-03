//
//  AddCardView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import SwiftData

struct AddCardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var issuer = ""
    @State private var closingDay = 15
    @State private var paymentDueDay = 20
    @State private var selectedColorIndex = 0
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Información Básica") {
                    TextField("Nombre de la tarjeta", text: $name)
                    
                    TextField("Banco emisor (opcional)", text: $issuer)
                }
                
                Section("Fechas Importantes") {
                    HStack {
                        Text("Día de corte")
                        Spacer()
                        Picker("Día de corte", selection: $closingDay) {
                            ForEach(1...31, id: \.self) { day in
                                Text("\(day)").tag(day)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                    
                    HStack {
                        Text("Día límite de pago")
                        Spacer()
                        Picker("Día límite de pago", selection: $paymentDueDay) {
                            ForEach(1...31, id: \.self) { day in
                                Text("\(day)").tag(day)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
                
                Section("Color de la Tarjeta") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(0..<Color.cardColors.count, id: \.self) { index in
                            Circle()
                                .fill(Color.cardColors[index])
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Circle()
                                        .stroke(Color.accentColor, lineWidth: selectedColorIndex == index ? 3 : 0)
                                )
                                .onTapGesture {
                                    selectedColorIndex = index
                                }
                        }
                    }
                }
                
                Section {
                    CardPreview(
                        name: name.isEmpty ? "Tu Tarjeta" : name,
                        issuer: issuer.isEmpty ? nil : issuer,
                        closingDay: closingDay,
                        paymentDueDay: paymentDueDay,
                        color: Color.cardColors[selectedColorIndex]
                    )
                } header: {
                    Text("Vista Previa")
                }
            }
            .navigationTitle("Nueva Tarjeta")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveCard()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
        .alert("Error", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var isFormValid: Bool {
        !name.trimmed().isEmpty &&
        closingDay >= 1 && closingDay <= 31 &&
        paymentDueDay >= 1 && paymentDueDay <= 31
    }
    
    private func getColorHex(for index: Int) -> String {
        let colorMap = [
            "#0A84FF", // BBVA Blue
            "#FF375F", // AMEX Red  
            "#34C759", // Cash Green
            "#FF9F0A", // Orange
            "#5856D6", // Purple
            "#FF2D92", // Pink
            "#32ADE6", // Cyan
            "#FFCC02", // Yellow
            "#8E8E93", // Gray
            "#AF52DE"  // Violet
        ]
        return colorMap[safe: index] ?? "#0A84FF"
    }
    
    private func saveCard() {
        guard closingDay != paymentDueDay else {
            alertMessage = "La fecha de corte y la fecha límite de pago no pueden ser iguales"
            showingAlert = true
            return
        }
        
        let card = Card(
            name: name.trimmed(),
            issuer: issuer.trimmed().isEmpty ? nil : issuer.trimmed(),
            closingDay: closingDay,
            paymentDueDay: paymentDueDay,
            colorHex: getColorHex(for: selectedColorIndex)
        )
        
        modelContext.insert(card)
        
        do {
            try modelContext.save()
            
            Task {
                await NotificationService.shared.scheduleCardNotifications(for: card)
            }
            
            dismiss()
        } catch {
            alertMessage = "Error al guardar la tarjeta: \(error.localizedDescription)"
            showingAlert = true
        }
    }
}

struct CardPreview: View {
    let name: String
    let issuer: String?
    let closingDay: Int
    let paymentDueDay: Int
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if let issuer = issuer {
                        Text(issuer)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
                
                Image(systemName: "creditcard.fill")
                    .font(.title)
                    .foregroundColor(.white.opacity(0.9))
            }
            
            Spacer()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Corte")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("\(closingDay)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Vencimiento")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("\(paymentDueDay)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
        }
        .padding()
        .frame(height: 120)
        .background(
            LinearGradient(
                colors: [color, color.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}