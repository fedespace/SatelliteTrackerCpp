//
//  AlertsModel.swift
//  SatelliteTracker
//
//  Created by Federica Lombardo on 06/10/2026.
//

import SwiftUI

@Observable
class AlertsModel {
    var alertResponse: [AlertResponse] = []
    var localString: [String] = []
    var aosDate: [Date] = []
//    var aosString: [String] { //string in UTC time
//        return alertResponse.sorted(by: { $0.id < $1.id }).map( {$0.aos} )
//    }
    var f1: DateFormatter { // from string UTC to date UTC
        let f = DateFormatter()
        f.dateFormat = "yyyy-M-d H:m:s.SSSSSS"
        f.timeZone = TimeZone(identifier: "UTC")
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }
    var utcDate_to_localString: DateFormatter { // from date UTC to string local
        let utcDate_to_localString = DateFormatter()
        utcDate_to_localString.dateFormat = "dd-MM-yyyy HH:mm:ss"
        utcDate_to_localString.timeZone = .current
        return utcDate_to_localString
    }
    var localDate: DateFormatter { // from string local to date local
        let localDate = DateFormatter()
        localDate.dateFormat = "dd-MM-yyyy HH:mm:ss"
        return localDate
    }
    var errorMessage: String = ""
    
    func fetchAOS_alerts(searchItem: String, start: Date, activeWindow: Double, gsLat: String, gsLon: String, gsAlt: String, gsMask: Int, onlyVisible: Bool, expectedQuality: QOS, desiredAlertTime: Int) async throws {
        do {
            alertResponse = try await AlertsService().fetchAOS_alerts(searchItem: searchItem, start: start, activeWindow: activeWindow, gsLat: gsLat, gsLon: gsLon, gsAlt: gsAlt, gsMask: gsMask, onlyVisible: onlyVisible, expectedQuality: expectedQuality, desiredAlertTime: desiredAlertTime)
            if alertResponse.count > 0 {
                let aosString = alertResponse.sorted(by: { $0.id < $1.id }).map( {$0.aos} )
                for item in 0..<alertResponse.count { // item in 0..<5 which means 0, 1, 2, 3, 4 (5 items)
                    let utcString = aosString[item]
                    let utcDate = f1.date(from: utcString)!
                    localString.append(utcDate_to_localString.string(from: utcDate))
                    aosDate.append(localDate.date(from: utcDate_to_localString.string(from: utcDate)) ?? Date())
                    print(localString)
                    print(aosDate)
                }
            }
        } catch {
            errorMessage = "error message triggered: \(error.localizedDescription)"
        }
    }
}
