//
//  PDFService.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation

@MainActor
class PDFService: ObservableObject {
    func generateMonthlyReport(
        kpis: MonthlyKPIs,
        expenses: [Expense],
        categoryData: [CategorySpendingData]
    ) -> Data? {
        // Generate a simple text-based report
        let reportContent = createReportContent(kpis: kpis, expenses: expenses, categoryData: categoryData)
        
        // For now, return the report as plain text data
        // In a future version, this could be enhanced to generate actual PDF
        return reportContent.data(using: .utf8)
    }
    
    private func createReportContent(kpis: MonthlyKPIs, expenses: [Expense], categoryData: [CategorySpendingData]) -> String {
        var content = ""
        
        // Title and date
        content += "REPORTE MENSUAL DE GASTOS\n"
        content += "========================\n\n"
        content += "Período: \(formatMonth(kpis.month))\n\n"
        
        // KPIs section
        content += "RESUMEN DEL MES\n"
        content += "---------------\n"
        content += "Total Gastado: \(formatCurrency(kpis.totalSpent))\n"
        content += "Total Ingresos: \(formatCurrency(kpis.totalIncome))\n"
        content += "Presupuesto Mensual: \(formatCurrency(kpis.monthlyLimit))\n"
        content += "Presupuesto Usado: \(String(format: "%.1f%%", kpis.budgetUsedPercentage))\n"
        content += "Presupuesto Restante: \(formatCurrency(kpis.remainingBudget))\n"
        content += "Balance: \(formatCurrency(kpis.totalIncome - kpis.totalSpent))\n\n"
        
        // Category spending
        content += "GASTOS POR CATEGORÍA\n"
        content += "--------------------\n"
        for category in categoryData {
            content += "\(category.category): \(formatCurrency(category.amount))\n"
        }
        content += "\n"
        
        // Expenses list
        content += "DETALLE DE GASTOS\n"
        content += "-----------------\n"
        content += "Fecha       | Descripción                    | Categoría      | Tarjeta        | Monto\n"
        content += "------------|--------------------------------|----------------|----------------|----------\n"
        
        for expense in expenses.prefix(50) { // Limit to first 50 expenses
            let dateStr = formatDate(expense.date).padding(toLength: 11, withPad: " ", startingAt: 0)
            let titleStr = String(expense.title.prefix(30)).padding(toLength: 30, withPad: " ", startingAt: 0)
            let categoryStr = String(expense.category.prefix(14)).padding(toLength: 14, withPad: " ", startingAt: 0)
            let cardStr = String(expense.card.name.prefix(14)).padding(toLength: 14, withPad: " ", startingAt: 0)
            let amountStr = formatCurrency(expense.amount)
            
            content += "\(dateStr) | \(titleStr) | \(categoryStr) | \(cardStr) | \(amountStr)\n"
        }
        
        content += "\n"
        
        // Footer
        content += "----------------------------------------\n"
        content += "Generado por Kontos App\n"
        content += "Fecha: \(formatDateTime(Date()))\n"
        
        return content
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        formatter.locale = Locale.current
        return formatter.string(from: date)
    }
    
    private func formatDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale.current
        return formatter.string(from: date)
    }
    
    private func formatMonth(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale.current
        return formatter.string(from: date).capitalized
    }
}