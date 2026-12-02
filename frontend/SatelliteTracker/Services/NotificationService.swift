//
//  NotificationService.swift
//  SatelliteTracker
//
//  Created by Federica Lombardo on 02/12/2026.
//

import SwiftUI
import Combine
import UserNotifications

class NotificationService: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    // Delegate will show banners
    
    var banner_AOS: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        f.timeZone = .current
        return f
    }
    
    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        var auth = false
        do {
            auth = try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            print("Permission not granted.")
        }
        return auth
    }
    
    // Read auth status (it can be reversed)
    func isAuth() async -> Bool {
        var isAuth = false
        let settings = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        if (settings == UNAuthorizationStatus.authorized || settings == UNAuthorizationStatus.provisional) {
            isAuth = true
        } else {
            isAuth = false
        }
        return isAuth
    }
    
    // How to show the notification
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        return [.banner, .list, .sound]
    }
    
    // init
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    // Schedule the notification
    func schedule(id: String, satName: String, aos: Date, leadTime: TimeInterval) async {
        // Time of notification considering alert lead time
        let fireDate = aos.addingTimeInterval(-leadTime)
        // Check new time is not in the past
        guard fireDate > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = "Pass alert for \(satName)"
        content.body = "Next pass starting in \(Int(leadTime/60)) min.\nAOS: \(banner_AOS.string(from: aos))"
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        //let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false) // [s]
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Not able to set the alarm.")
        }
        
        
    }
    
}
