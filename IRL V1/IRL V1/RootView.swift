//
//  RootView.swift
//  IRL V1
//
//  Created by Runny1 on 17/01/2026.
//

import SwiftUI

struct RootView: View {
    @ObservedObject var appState: AppState
    
    var body: some View {
        if appState.isBooting {
            ProgressView()
        } else if let error = appState.authError {
            Text(error)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .padding()
        } else if appState.isAuthenticated {
            NameOnboardingView()
                .environmentObject(appState)
        }
    }
}

#Preview {
    RootView(appState: AppState())
}
