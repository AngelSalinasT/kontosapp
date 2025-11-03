//
//  NotificationService.swift
//  Kontos
//
//  Created by Angel Salinas Terrazas on 30/08/25.
//

import Foundation
import UserNotifications
import SwiftData

@MainActor
class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    private init() {}
    
    func requestPermission() async {
        do {
            _ = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            await checkAuthorizationStatus()
        } catch {
            print("Error requesting notification permission: \(error)")
            await MainActor.run {
                self.authorizationStatus = .denied
            }
        }
    }
    
    func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        await MainActor.run {
            self.authorizationStatus = settings.authorizationStatus
        }
    }
    
    func scheduleCardNotifications(for card: Card) async {
        guard authorizationStatus == .authorized else {
            await requestPermission()
            return
        }
        
        await removeCardNotifications(for: card)
        
        await scheduleClosingDayNotification(for: card)
        await schedulePaymentDueNotification(for: card)
    }
    
    private func scheduleClosingDayNotification(for card: Card) async {
        let content = UNMutableNotificationContent()
        content.title = "Fecha de Corte - \(card.name)"
        content.body = "Hoy es la fecha de corte de tu tarjeta \(card.name). Revisa tus gastos del período."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.day = card.closingDay
        dateComponents.hour = 9
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let identifier = "card.\(card.id).closing"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("Scheduled closing day notification for card: \(card.name)")
        } catch {
            print("Error scheduling closing day notification: \(error)")
        }
    }
    
    private func schedulePaymentDueNotification(for card: Card) async {
        let content = UNMutableNotificationContent()
        content.title = "Fecha Límite de Pago - \(card.name)"
        content.body = "Hoy es la fecha límite de pago de tu tarjeta \(card.name). ¡No olvides realizar tu pago!"
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.day = card.paymentDueDay
        dateComponents.hour = 9
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let identifier = "card.\(card.id).due"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("Scheduled payment due notification for card: \(card.name)")
        } catch {
            print("Error scheduling payment due notification: \(error)")
        }
    }
    
    func removeCardNotifications(for card: Card) async {
        let identifiers = [
            "card.\(card.id).closing",
            "card.\(card.id).due"
        ]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        print("Removed notifications for card: \(card.name)")
    }
    
    func scheduleAllCardNotifications(cards: [Card]) async {
        for card in cards {
            await scheduleCardNotifications(for: card)
        }
    }
    
    func removeAllCardNotifications(cards: [Card]) async {
        for card in cards {
            await removeCardNotifications(for: card)
        }
    }
    
    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
}