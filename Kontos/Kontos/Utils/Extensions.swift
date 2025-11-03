//
//  Extensions.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import SwiftUI

// MARK: - Color Extensions
extension Color {
    init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: "#", with: "")
        guard s.count == 6 || s.count == 8 else { return nil }
        if s.count == 6 { s = "FF" + s } // agrega alfa si falta
        var v: UInt64 = 0
        guard Scanner(string: s).scanHexInt64(&v) else { return nil }
        let a = Double((v & 0xFF000000) >> 24) / 255
        let r = Double((v & 0x00FF0000) >> 16) / 255
        let g = Double((v & 0x0000FF00) >> 8)  / 255
        let b = Double( v & 0x000000FF)        / 255
        self = Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
    
    static let cardColors: [Color] = [
        Color(hex: "#0A84FF") ?? .blue,    // BBVA Blue
        Color(hex: "#FF375F") ?? .red,     // AMEX Red  
        Color(hex: "#34C759") ?? .green,   // Cash Green
        Color(hex: "#FF9F0A") ?? .orange,  // Orange
        Color(hex: "#5856D6") ?? .purple,  // Purple
        Color(hex: "#FF2D92") ?? .pink,    // Pink
        Color(hex: "#32ADE6") ?? .cyan,    // Cyan
        Color(hex: "#FFCC02") ?? .yellow,  // Yellow
        Color(hex: "#8E8E93") ?? .gray,    // Gray
        Color(hex: "#AF52DE") ?? .purple   // Violet
    ]
}

// MARK: - Date Extensions
extension Date {
    var startOfMonth: Date {
        let calendar = Calendar.current
        return calendar.dateInterval(of: .month, for: self)?.start ?? self
    }
    
    var endOfMonth: Date {
        let calendar = Calendar.current
        return calendar.dateInterval(of: .month, for: self)?.end ?? self
    }
    
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    func isSameMonth(as date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(self, equalTo: date, toGranularity: .month)
    }
    
    func monthYearString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale.current
        return formatter.string(from: self).capitalized
    }
    
    func shortDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }
    
    func mediumDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }
    
    func daysUntil(_ date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: self, to: date).day ?? 0
    }
}

// MARK: - Double Extensions
extension Double {
    func currencyString() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: self)) ?? "$0.00"
    }
    
    func percentageString(decimalPlaces: Int = 1) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.minimumFractionDigits = decimalPlaces
        formatter.maximumFractionDigits = decimalPlaces
        return formatter.string(from: NSNumber(value: self / 100)) ?? "0%"
    }
    
    func compactCurrencyString() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        
        if self >= 1000000 {
            formatter.positiveSuffix = "M"
            return formatter.string(from: NSNumber(value: self / 1000000)) ?? "$0M"
        } else if self >= 1000 {
            formatter.positiveSuffix = "K"
            return formatter.string(from: NSNumber(value: self / 1000)) ?? "$0K"
        } else {
            return formatter.string(from: NSNumber(value: self)) ?? "$0"
        }
    }
}

// MARK: - String Extensions
extension String {
    func trimmed() -> String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    var isNotEmpty: Bool {
        return !self.trimmed().isEmpty
    }
}

// MARK: - Array Extensions
extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(.regularMaterial)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    func primaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.accentColor)
            .cornerRadius(10)
    }
    
    func secondaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.accentColor)
            .padding()
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.accentColor, lineWidth: 1)
            )
    }
}