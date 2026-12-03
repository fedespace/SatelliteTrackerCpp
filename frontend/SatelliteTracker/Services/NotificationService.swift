//
//  NotificationService.swift
//  SatelliteTracker
//
//  Created by Federica Lombardo on 02/12/2026.
//

import SwiftUI
import Combine
import UserNotifications

@MainActor
class NotificationService: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    // Delegate will show banners
    
    @Published var pending: [UNNotificationRequest] = []
    var dates: [Date] = []
    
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
    func schedule(satName: String, aos: [Date], leadTime: TimeInterval) async {
        for t in aos {
            // Time of notification considering alert lead time
            let fireDate = t.addingTimeInterval(-leadTime)
            // Check new time is not in the past
            guard fireDate > Date() else { return }
            let content = UNMutableNotificationContent()
            let bannerAOStime = banner_AOS.string(from: t)
            content.title = "Pass alert for \(satName)"
            content.body = "Next pass starting in \(Int(leadTime/60)) min.\nAOS: \(banner_AOS.string(from: t))"
            content.sound = .default
            content.userInfo = ["satellite": satName, "aos": bannerAOStime, "leadTime": "\(String(Int(leadTime/60))) min"]
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            //let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false) // [s]
            let id = "\(banner_AOS.string(from: t))\(satName)"
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
            do {
                try await UNUserNotificationCenter.current().add(request)
            } catch {
                print("Not able to set the alarm.")
            }
            dates = pending.compactMap { request in
                (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate()
            }
        }
    }
    
    func removeAlert(id: String) async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        await refresh()
    }
    
    func refresh() async {
        // Read the requests & remove expired ones
        let requests = await UNUserNotificationCenter.current().pendingNotificationRequests()
        let expired = requests.filter { request in
            guard let date = (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() else {
                return true
            }
            return date <= Date.now
        }
        let ids = expired.map { $0.identifier }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        
        // Saving the pending array as the sorted requests by trigger date/time
        pending = requests.sorted { first, second in
            let firstDate = (first.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() ?? .distantFuture
            let secondDate = (second.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() ?? .distantFuture
            return firstDate < secondDate
        }
    }
}
