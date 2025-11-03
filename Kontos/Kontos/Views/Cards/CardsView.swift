//
//  CardsView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import SwiftData

struct CardsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var cards: [Card]
    
    @State private var showingAddCard = false
    @State private var selectedCard: Card?
    @State private var showingCardDetail = false
    
    init() {
        _cards = Query(sort: [SortDescriptor(\.name)])
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if cards.isEmpty {
                    emptyStateView
                } else {
                    cardsList
                }
            }
            .navigationTitle("Tarjetas")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddCard = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddCard) {
                AddCardView()
            }
            .sheet(item: $selectedCard) { card in
                CardDetailView(card: card)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: Constants.UI.largeSpacing) {
            Image(systemName: "creditcard.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No tienes tarjetas registradas")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Agrega tu primera tarjeta para comenzar a trackear tus gastos")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Agregar Tarjeta") {
                showingAddCard = true
            }
            .primaryButtonStyle()
            .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.thickMaterial)
    }
    
    private var cardsList: some View {
        ScrollView {
            LazyVStack(spacing: Constants.UI.mediumSpacing) {
                ForEach(cards) { card in
                    CardView(card: card)
                        .onTapGesture {
                            selectedCard = card
                            showingCardDetail = true
                        }
                        .contextMenu {
                            Button {
                                selectedCard = card
                                showingCardDetail = true
                            } label: {
                                Label("Ver Detalles", systemImage: "info.circle")
                            }
                            
                            Button(role: .destructive) {
                                deleteCard(card)
                            } label: {
                                Label("Eliminar", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
        }
    }
    
    private func deleteCard(_ card: Card) {
        withAnimation {
            modelContext.delete(card)
            try? modelContext.save()
        }
    }
}