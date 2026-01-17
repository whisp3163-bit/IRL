//
//  FeedView.swift
//  IRL V1
//
//  Created by Runny1 on 17/01/2026.
//

import SwiftUI

struct Post: Identifiable {
    let id: UUID
    let imagePath: String
    let caption: String?
    let userName: String
}

struct FeedView: View {
    @State private var posts: [Post] = []
    @State private var isLoading: Bool = true
    @State private var error: String? = nil
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if isLoading {
                VStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    Text("Loading...")
                        .foregroundColor(.white)
                        .padding(.top, 20)
                }
            } else if let error = error {
                VStack {
                    Text("Error")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Text(error)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            } else if posts.isEmpty {
                VStack(spacing: 12) {
                    Text("Nothing here yet")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Text("Be the first to post on IRL")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
            } else {
                ScrollView(.vertical) {
                    LazyVStack(spacing: 0) {
                        ForEach(posts) { post in
                            PostView(post: post)
                                .frame(height: UIScreen.main.bounds.height)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .scrollIndicators(.hidden)
            }
        }
        .task {
            await loadPosts()
        }
    }
    
    private func loadPosts() async {
        // Mock implementation for testing - replace with real Supabase call later
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.posts = [
                Post(
                    id: UUID(),
                    imagePath: "test1.jpg",
                    caption: "Welcome to IRL!",
                    userName: "Test User"
                ),
                Post(
                    id: UUID(),
                    imagePath: "test2.jpg", 
                    caption: "Second post",
                    userName: "Another User"
                )
            ]
            self.isLoading = false
        }
    }
}

struct PostView: View {
    let post: Post
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: imageURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.black
            }

            LinearGradient(
                colors: [.clear, .black.opacity(0.6)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 6) {
                if let caption = post.caption {
                    Text(caption)
                        .font(.headline)
                        .foregroundColor(.white)
                }

                Text(post.userName)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding()
        }
        .clipped()
    }
    
    private var imageURL: URL? {
        // Mock image URL for testing - replace with real Supabase Storage URL later
        URL(string: "https://picsum.photos/400/800?random=\(post.id)")
    }
}

#Preview {
    FeedView()
}
