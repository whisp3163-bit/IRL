//
//  SchoolPickerView.swift
//  IRL V1
//
//  Created by Runny1 on 17/01/2026.
//

import SwiftUI

struct School: Identifiable, Decodable {
    let id: UUID
    let name: String
}

struct SchoolPickerView: View {
    @EnvironmentObject var appState: AppState
    @State private var schools: [School] = []
    @State private var isLoading: Bool = true
    @State private var error: String? = nil
    @State private var isUpdating: Bool = false
    
    var body: some View {
        if isLoading {
            VStack {
                Spacer()
                ProgressView()
                Spacer()
            }
            .background(Color.white)
        } else if let error = error {
            VStack {
                Spacer()
                Text(error)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            }
            .background(Color.white)
        } else {
            VStack(spacing: 24) {
                Spacer()
                
                VStack(spacing: 8) {
                    Text("Choose your community")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("This helps IRL show you people you'll relate to.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 12) {
                    ForEach(schools) { school in
                        Button(action: {
                            Task {
                                await selectSchool(school)
                            }
                        }) {
                            HStack {
                                Text(school.name)
                                    .foregroundColor(.primary)
                                    .font(.body)
                                Spacer()
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .disabled(isUpdating)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .background(Color.white)
            .task {
                await loadSchools()
            }
        }
    }
    
    @MainActor
    private func loadSchools() async {
        do {
            let response = try await appState.supabase
                .from("schools")
                .select("id, name")
                .order("name")
                .execute()
            
            let fetchedSchools = try response.decoded(as: [School].self)
            schools = fetchedSchools
            isLoading = false
        } catch {
            self.error = "Failed to load schools: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    @MainActor
    private func selectSchool(_ school: School) async {
        guard !isUpdating else { return }
        
        isUpdating = true
        error = nil
        
        do {
            // Get current session
            let session = try await appState.supabase.auth.session
            guard let userId = session.user?.id else {
                error = "Authentication session not found"
                isUpdating = false
                return
            }
            
            // Update user's school_id
            try await appState.supabase
                .from("users")
                .update(["school_id": school.id.uuidString])
                .eq("id", value: userId.uuidString)
                .execute()
            
            // Navigate to FeedView
            appState.currentView = .feed
            
        } catch {
            error = "Failed to save selection: \(error.localizedDescription)"
        }
        
        isUpdating = false
    }
}

#Preview {
    SchoolPickerView()
        .environmentObject(AppState())
}
