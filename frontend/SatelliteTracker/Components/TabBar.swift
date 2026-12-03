//
//  TabBar.swift
//  SatelliteTracker
//
//  Created by Federica Lombardo on 20/05/2026.
//

import SwiftUI

enum SelectedTab: String, CaseIterable {
    case menu_map2d
    case menu_map3d
    case menu_gs
    case menu_alerts
}

struct TabBar: View {
    
    @State private var selectedTab: SelectedTab = .menu_map2d
    @State private var menuItemsList = SelectedTab.allCases
    @State private var sat: String = ""
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var inputType: InputOptions = .name
    @State private var searchItem: String?
    @State private var gtViewModel = GroundTrackViewModel()
    @State private var showDetails: Bool = false
    @State private var offsetBubble: CGFloat = -89.0
    @State private var detailsSatellite: SatelliteDetails = .empty
    @State private var alertModel = AlertsModel()

    
    var body: some View {
        
        ZStack (alignment: .bottom) {
            
            // Assign the number to the tab
            switch(selectedTab) {
            case .menu_map2d:
                Homepage(inputType: $inputType, searchItem: $searchItem, gtViewModel: $gtViewModel, startTime: $startTime, endTime: $endTime, showDetails: $showDetails, detailsSatellite: $detailsSatellite, sat: $sat)
            case .menu_map3d:
                Map3d(gtViewModel: $gtViewModel, detailsSatellite: $detailsSatellite, coord3dmap: .constant(gtViewModel.coord3dmap), startTime: $startTime, endTime: $endTime)
            case .menu_gs:
                GS(satellite: $sat, startTime: $startTime, endTime: $endTime, inputType: $inputType, searchItem: $searchItem, gtViewModel: $gtViewModel)
            case .menu_alerts:
                Alert(alertModel: $alertModel)
            }
            
            
            
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .frame(width: 250, height: 55)
                    .glassEffect(.regular)
                
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color.ivoryMist.opacity(0.2))
                    .frame(width: 60, height: 45)
                    .offset(x: offsetBubble)
                    .animation(.easeOut(duration: 0.5), value: offsetBubble)
                    
                HStack (spacing: 30) {
                    ForEach (SelectedTab.allCases, id: \.self) { opt in
                        Button(action: {
                            selectedTab = opt
                            offsetBubble = CGFloat((SelectedTab.allCases.firstIndex(of: opt)!)) * 60 - 91
                        }) {
                            Image(opt.rawValue)
                                .resizable()
                                .frame(width: 30, height: 30)
                                .foregroundStyle((selectedTab == .menu_map2d && showDetails) ? Color.prussianBlue : Color.ivoryMist)
                                .opacity(selectedTab == opt ? 1 : 0.7)
                        }
                    }
                }
                .frame(width: 250)
                .zIndex(100.0)
                
            }
            .offset(y: 15)
            .frame(width: 300)
            
            
        }
        .environmentObject(NotificationService())
    }
}
            

#Preview {
    TabBar()
}
