//
//  AlertsService.swift
//  SatelliteTracker
//
//  Created by Federica Lombardo on 06/10/2026.
//

import SwiftUI

struct AlertsService {
    
    func fetchAOS_alerts(searchItem: String, start: Date, activeWindow: Double, gsLat: String, gsLon: String, gsAlt: String, gsMask: Int, onlyVisible: Bool, expectedQuality: QOS, desiredAlertTime: Int) async throws -> [AlertResponse] {
        
        // Date and time formatters
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone(identifier: "UTC")!
        
        // Evaluation of the input
        var input: InputOptions = .name
        let trimmed = searchItem.trimmingCharacters(in: .whitespacesAndNewlines)
        if (trimmed.count <= 9 && trimmed.allSatisfy{ $0.isASCII && $0.isNumber }) {
            input = .norad
        }
        
        // Definitions of QOS
        var thresholdQOS: String {
            switch(expectedQuality){
            case .poor: return "POOR"
            case .fair: return "FAIR"
            case .good: return "GOOD"
            case .great: return "EXCELLENT"
            }
        }
        
        // Request variable init
        let req = AlertRequest(
            input: input.rawValue,
            item: searchItem,
            start: formatter.string(from: start),
            end: formatter.string(from: start.addingTimeInterval(activeWindow)),
            lat: gsLat,
            lon: gsLon,
            alt: gsAlt,
            mask: gsMask,
            visible: onlyVisible,
            expQuality: thresholdQOS,
            alertLeadTime: desiredAlertTime // this is measured in [min]
        )
        
        // Sending the request
        var request = URLRequest(url: URL(string: "http://localhost:8080/alerts")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(req)
        let (data, _) = try await URLSession.shared.data(for:request)
        //print(String(data: data, encoding: .utf8) ?? "no data")
        return try JSONDecoder().decode([AlertResponse].self, from: data)
    }
}

