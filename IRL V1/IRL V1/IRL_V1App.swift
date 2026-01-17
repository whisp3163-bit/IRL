//
//  IRL_V1App.swift
//  IRL V1
//
//  Created by Runny1 on 17/01/2026.
//

import SwiftUI

@main
struct IRL_V1App: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            RootView(appState: appState)
                .task {
                    appState.boot()
                }
        }
    }
}
