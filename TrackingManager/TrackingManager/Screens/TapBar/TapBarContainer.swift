//
//  TapBarContainer.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-24.
//

import SwiftUI

struct TapBarButtonContainer: View {
    @Environment(\.colorScheme) private var colorscheme
    let tabs: [TabBarItem]
    @Binding var selectedTab: TabBarItem
  
    var body: some View {
        TapBarContainerView{
            HStack(alignment: .center, spacing: 0) {
                ForEach(tabs, id: \.self) { tab in
                    
                    TapButtons(
                        icon: tab.systemImage,
                        isSelected: selectedTab == tab
                    ) {
                        selectedTab = tab
                    }
                    
                }
                
            }
            .scrollIndicators(.hidden)
            .padding(.vertical,10)
        }
      
    }
}
 
