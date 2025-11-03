//
//  CardView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI

struct CardView: View {
    let card: Card
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.UI.mediumSpacing) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if let issuer = card.issuer {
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
                    
                    Text("\(card.closingDay)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Vencimiento")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("\(card.paymentDueDay)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            
            HStack {
                Text("Próximo pago: \(card.nextPaymentDue.shortDateString())")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
            }
        }
        .padding(Constants.UI.cardPadding)
        .frame(height: 180)
        .background(
            LinearGradient(
                colors: [cardColor, cardColor.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(Constants.UI.cornerRadius)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
    
    private var cardColor: Color {
        if let colorHex = card.colorHex {
            return Color(hex: colorHex) ?? .accentColor
        }
        
        let colorIndex = abs(card.name.hashValue) % Color.cardColors.count
        return Color.cardColors[colorIndex]
    }
}