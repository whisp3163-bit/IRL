//
//  AppState.swift
//  IRL V1
//
//  Created by Runny1 on 17/01/2026.
//

import SwiftUI
import Supabase

enum CurrentView {
    case nameOnboarding
    case schoolPicker
    case feed
}

class AppState: ObservableObject {
    // MARK: - Properties
    @Published var isBooting: Bool = true
    @Published var isAuthenticated: Bool = false
    @Published var authError: String? = nil
    @Published var currentView: CurrentView = .nameOnboarding
    
    // MARK: - Supabase Client
    let supabase = SupabaseClient(
        supabaseURL: URL(string: "https://fmkalfzhoqtwktuwaqgo.supabase.co")!,
        supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZta2FsZnpob3F0d2t0dXdhcWdvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgxMzc4ODQsImV4cCI6MjA4MzcxMzg4NH0.OlXOxFghfShJ8nIyzqmOHqueyKieFd7gn7IPl1eBZrg"
    )
    
    // MARK: - Boot Logic
    func boot() {
        Task {
            do {
                // Check for existing session
                let session = try await supabase.auth.session
                
                if session.user != nil {
                    // Session exists, check user profile
                    try await checkUserStatus()
                    await MainActor.run {
                        isAuthenticated = true
                        isBooting = false
                    }
                } else {
                    // No session, sign in anonymously
                    try await signInAnonymously()
                    await MainActor.run {
                        isAuthenticated = true
                        isBooting = false
                    }
                }
            } catch {
                await MainActor.run {
                    authError = "Authentication failed: \(error.localizedDescription)"
                    isBooting = false
                }
            }
        }
    }
    
    // MARK: - User Status Check
    private func checkUserStatus() async throws {
        guard let userId = try await supabase.auth.session.user?.id else {
            throw NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "No user ID found"])
        }
        
        let response = try await supabase
            .from("users")
            .select("name, school_id")
            .eq("id", value: userId.uuidString)
            .single()
            .execute()
        
        if let data = response.data {
            let user = try JSONDecoder().decode([String: Any?].self, from: data)
            let hasName = user["name"] as? String != nil
            let hasSchool = user["school_id"] as? String != nil
            
            await MainActor.run {
                if !hasName {
                    currentView = .nameOnboarding
                } else if !hasSchool {
                    currentView = .schoolPicker
                } else {
                    currentView = .feed
                }
            }
        }
    }
    
    // MARK: - Anonymous Sign-In
    private func signInAnonymously() async throws {
        try await supabase.auth.signInAnonymously()
    }
}
