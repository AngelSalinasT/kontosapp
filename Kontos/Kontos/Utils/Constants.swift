//
//  Constants.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation

struct Constants {
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let cardPadding: CGFloat = 16
        static let sectionSpacing: CGFloat = 20
        static let smallSpacing: CGFloat = 8
        static let mediumSpacing: CGFloat = 16
        static let largeSpacing: CGFloat = 24
    }
    
    struct Animation {
        static let defaultDuration: Double = 0.3
        static let shortDuration: Double = 0.2
        static let longDuration: Double = 0.5
    }
    
    struct Limits {
        static let maxCardNameLength = 50
        static let maxExpenseTitleLength = 100
        static let maxIncomeTitleLength = 100
        static let minClosingDay = 1
        static let maxClosingDay = 31
        static let minPaymentDueDay = 1
        static let maxPaymentDueDay = 31
        static let maxExpenseAmount = 1000000.0
        static let maxIncomeAmount = 10000000.0
        static let maxBudgetAmount = 10000000.0
    }
    
    struct UserDefaults {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let notificationsEnabled = "notificationsEnabled"
        static let preferredCurrency = "preferredCurrency"
        static let isDemoDataSeeded = "isDemoDataSeeded"
    }
}

enum AppError: LocalizedError {
    case invalidAmount
    case invalidDate
    case invalidCardData
    case saveFailed
    case deleteFailed
    case notificationPermissionDenied
    case pdfGenerationFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidAmount:
            return "El monto ingresado no es válido"
        case .invalidDate:
            return "La fecha seleccionada no es válida"
        case .invalidCardData:
            return "Los datos de la tarjeta no son válidos"
        case .saveFailed:
            return "Error al guardar los datos"
        case .deleteFailed:
            return "Error al eliminar el elemento"
        case .notificationPermissionDenied:
            return "Permisos de notificaciones denegados"
        case .pdfGenerationFailed:
            return "Error al generar el reporte PDF"
        }
    }
}