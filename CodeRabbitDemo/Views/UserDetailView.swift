//
//  UserDetailView.swift
//  CodeRabbitDemo
//
//  Created by Berkay Çetinkaya on 16.10.2025.
//

import SwiftUI

struct UserDetailView: View {
    @State var user: User
    @ObservedObject var userService: UserService
    @Environment(\.dismiss) private var dismiss
    
    @State private var isEditing = false
    @State private var editedName: String
    @State private var editedEmail: String
    @State private var editedAge: String
    @State private var showingDeleteAlert = false
    
    init(user: User, userService: UserService) {
        self.user = user
        self.userService = userService
        self._editedName = State(initialValue: user.name)
        self._editedEmail = State(initialValue: user.email)
        self._editedAge = State(initialValue: String(user.age))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Personal Information")) {
                    if isEditing {
                        TextField("Name", text: $editedName)
                        TextField("Email", text: $editedEmail)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        TextField("Age", text: $editedAge)
                            .keyboardType(.numberPad)
                    } else {
                        HStack {
                            Text("Name")
                            Spacer()
                            Text(user.name)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Email")
                            Spacer()
                            Text(user.email)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Age")
                            Spacer()
                            Text("\(user.age)")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("Status")) {
                    HStack {
                        Text("Status")
                        Spacer()
                        HStack {
                            Circle()
                                .fill(user.isActive ? Color.green : Color.gray)
                                .frame(width: 8, height: 8)
                            Text(user.isActive ? "Active" : "Inactive")
                                .foregroundColor(user.isActive ? .green : .gray)
                        }
                    }
                    
                    HStack {
                        Text("Age Group")
                        Spacer()
                        Text(user.ageGroup)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Email Valid")
                        Spacer()
                        HStack {
                            Image(systemName: user.isValidEmail() ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(user.isValidEmail() ? .green : .red)
                            Text(user.isValidEmail() ? "Valid" : "Invalid")
                                .foregroundColor(user.isValidEmail() ? .green : .red)
                        }
                    }
                }
                
                Section(header: Text("Account Information")) {
                    HStack {
                        Text("Created")
                        Spacer()
                        Text(user.createdAt, style: .date)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("User ID")
                        Spacer()
                        Text(user.id.uuidString.prefix(8))
                            .foregroundColor(.secondary)
                            .font(.system(.caption, design: .monospaced))
                    }
                }
                
                Section {
                    Button(action: {
                        showingDeleteAlert = true
                    }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete User")
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("User Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if isEditing {
                        Button("Save") {
                            saveChanges()
                        }
                    } else {
                        Button("Edit") {
                            isEditing = true
                        }
                    }
                }
            }
            .alert("Delete User", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteUser()
                }
            } message: {
                Text("Are you sure you want to delete \(user.name)? This action cannot be undone.")
            }
        }
    }
    
    private func saveChanges() {
        // Basic validation - could be improved
        if !editedName.isEmpty && !editedEmail.isEmpty {
            var updatedUser = user
            updatedUser.name = editedName
            updatedUser.email = editedEmail
            updatedUser.age = Int(editedAge) ?? user.age
            
            userService.updateUser(updatedUser)
            user = updatedUser
            isEditing = false
        }
    }
    
    private func deleteUser() {
        userService.deleteUser(user)
        dismiss()
    }
}

#Preview {
    UserDetailView(user: User.sampleUsers[0], userService: UserService())
}
