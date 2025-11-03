//
//  DashboardView.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var analyticsService: AnalyticsService?
    @State private var selectedMonth = Date()
    @State private var kpis: MonthlyKPIs?
    @State private var categoryData: [CategorySpendingData] = []
    @State private var cardData: [CardSpendingData] = []
    @State private var dailyTrend: [DailySpendingData] = []
    @State private var upcomingPayments: [UpcomingPayment] = []
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Constants.UI.sectionSpacing) {
                    monthPickerSection
                    
                    if let kpis = kpis {
                        kpiCardsSection(kpis)
                        budgetProgressSection(kpis)
                        upcomingPaymentsSection
                        chartsSection
                    } else {
                        loadingView
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .onAppear {
                setupAnalyticsService()
                loadData()
            }
            .onChange(of: selectedMonth) { _, _ in
                loadData()
            }
        }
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
    
    private func kpiCardsSection(_ kpis: MonthlyKPIs) -> some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: Constants.UI.mediumSpacing) {
            KPICard(
                title: "Total Gastado",
                value: kpis.totalSpent.currencyString(),
                icon: "creditcard.fill",
                color: .red
            )
            
            KPICard(
                title: "Total Ingresos",
                value: kpis.totalIncome.currencyString(),
                icon: "plus.circle.fill",
                color: .green
            )
            
            KPICard(
                title: "Presupuesto Usado",
                value: kpis.budgetUsedPercentage.percentageString(),
                icon: "chart.pie.fill",
                color: kpis.budgetUsedPercentage > 80 ? .orange : .blue
            )
            
            KPICard(
                title: "Balance",
                value: (kpis.totalIncome - kpis.totalSpent).currencyString(),
                icon: "equal.circle.fill",
                color: kpis.totalIncome >= kpis.totalSpent ? .green : .red
            )
        }
    }
    
    private func budgetProgressSection(_ kpis: MonthlyKPIs) -> some View {
        VStack(alignment: .leading, spacing: Constants.UI.smallSpacing) {
            HStack {
                Text("Progreso del Presupuesto")
                    .font(.headline)
                Spacer()
                Text("\(kpis.totalSpent.currencyString()) / \(kpis.monthlyLimit.currencyString())")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            ProgressView(value: min(kpis.budgetUsedPercentage / 100, 1.0))
                .progressViewStyle(LinearProgressViewStyle())
                .tint(kpis.budgetUsedPercentage > 100 ? .red : 
                      kpis.budgetUsedPercentage > 80 ? .orange : .green)
            
            Text("Restante: \(kpis.remainingBudget.currencyString())")
                .font(.caption)
                .foregroundColor(kpis.remainingBudget >= 0 ? .green : .red)
        }
        .cardStyle()
    }
    
    private var upcomingPaymentsSection: some View {
        Group {
            if !upcomingPayments.isEmpty {
                VStack(alignment: .leading, spacing: Constants.UI.smallSpacing) {
                    Text("Próximos Pagos")
                        .font(.headline)
                    
                    ForEach(upcomingPayments.prefix(3)) { payment in
                        UpcomingPaymentRow(payment: payment)
                    }
                }
                .cardStyle()
            }
        }
    }
    
    private var chartsSection: some View {
        VStack(spacing: Constants.UI.sectionSpacing) {
            if !categoryData.isEmpty {
                CategoryChartCard(data: categoryData)
            }
            
            if !cardData.isEmpty {
                CardSpendingChartCard(data: cardData)
            }
            
            if !dailyTrend.isEmpty {
                DailyTrendChartCard(data: dailyTrend)
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: Constants.UI.mediumSpacing) {
            ProgressView("Cargando datos...")
                .progressViewStyle(CircularProgressViewStyle())
            
            Text("Preparando tu dashboard")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private func setupAnalyticsService() {
        if analyticsService == nil {
            analyticsService = AnalyticsService(modelContext: modelContext)
        }
    }
    
    private func loadData() {
        guard let analyticsService = analyticsService else { return }
        
        Task { @MainActor in
            kpis = analyticsService.getMonthlyKPIs(for: selectedMonth)
            categoryData = analyticsService.getCategorySpending(for: selectedMonth)
            cardData = analyticsService.getCardSpending(for: selectedMonth)
            dailyTrend = analyticsService.getDailyTrend(for: selectedMonth)
            upcomingPayments = analyticsService.getUpcomingPayments()
        }
    }
    
    private func previousMonth() {
        selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
    }
    
    private func nextMonth() {
        selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
    }
}