//
//  NameOnboardingView.swift
//  IRL V1
//
//  Created by Runny1 on 17/01/2026.
//

import SwiftUI

struct NameOnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var name: String = ""
    @State private var isSaving: Bool = false
    @State private var error: String? = nil
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 8) {
                Text("What's your name?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("This is how people will see you on IRL.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            VStack(spacing: 16) {
                TextField("Your name", text: $name)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .textInputAutocapitalization(.words)
                    .disabled(isSaving)
                
                Button(action: {
                    Task {
                        await saveUser()
                    }
                }) {
                    HStack {
                        if isSaving {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        }
                        Text("Continue")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(name.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 && !isSaving ? Color.black : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 || isSaving)
                
                if let error = error {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
        }
        .background(Color.white)
    }
    
    @MainActor
    private func saveUser() async {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard trimmed.count >= 2 else {
            error = "Name must be at least 2 characters long"
            return
        }
        
        isSaving = true
        error = nil
        
        do {
            // Get current session
            let session = try await appState.supabase.auth.session
            guard let userId = session.user?.id else {
                error = "Authentication session not found"
                isSaving = false
                return
            }
            
            // Insert user with conflict handling
            try await appState.supabase
                .from("users")
                .insert([
                    "id": userId.uuidString,
                    "name": trimmed
                ])
                .execute()
            
            // Success - navigate to school picker
            appState.currentView = .schoolPicker
            
        } catch {
            // Check if this is a unique violation (user already exists)
            let errorString = error.localizedDescription.lowercased()
            if errorString.contains("duplicate") || errorString.contains("unique") || errorString.contains("conflict") {
                // User already exists - navigate to school picker
                appState.currentView = .schoolPicker
            } else {
                error = "Failed to save profile: \(error.localizedDescription)"
            }
        }
        
        isSaving = false
    }
}

#Preview {
    NameOnboardingView()
        .environmentObject(AppState())
}
