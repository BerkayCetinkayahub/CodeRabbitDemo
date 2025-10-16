//
//  ContentView.swift
//  CodeRabbitDemo
//
//  Created by Berkay Çetinkaya on 16.10.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var userService = UserService()
    @State private var searchText = ""
    @State private var showingAddUser = false
    @State private var selectedUser: User?
    
    var filteredUsers: [User] {
        userService.searchUsers(query: searchText)
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                // User List
                if userService.isLoading {
                    ProgressView("Loading users...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if filteredUsers.isEmpty {
                    VStack {
                        Image(systemName: "person.3")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text(searchText.isEmpty ? "No users found" : "No users match your search")
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(filteredUsers) { user in
                        UserRowView(user: user) {
                            selectedUser = user
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Users")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddUser = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddUser) {
                AddUserView(userService: userService)
            }
            .sheet(item: $selectedUser) { user in
                UserDetailView(user: user, userService: userService)
            }
        }
        .onAppear {
            userService.loadUsers()
        }
    }
}

struct UserRowView: View {
    let user: User
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text("Age: \(user.age)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(user.ageGroup)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(user.isAdult() ? Color.green.opacity(0.2) : Color.orange.opacity(0.2))
                            .foregroundColor(user.isAdult() ? .green : .orange)
                            .cornerRadius(4)
                    }
                }
                
                Spacer()
                
                VStack {
                    Circle()
                        .fill(user.isActive ? Color.green : Color.gray)
                        .frame(width: 12, height: 12)
                    
                    Text(user.isActive ? "Active" : "Inactive")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search users...", text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
    }
}

#Preview {
    ContentView()
}
