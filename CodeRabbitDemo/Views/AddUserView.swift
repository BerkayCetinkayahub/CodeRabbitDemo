//
//  AddUserView.swift
//  CodeRabbitDemo
//
//  Created by Berkay Çetinkaya on 16.10.2025.
//

import SwiftUI

struct AddUserView: View {
    @ObservedObject var userService: UserService
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var email = ""
    @State private var age = ""
    @State private var showingValidationErrors = false
    @State private var validationErrors: [String] = []
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("User Information")) {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                    
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    TextField("Age", text: $age)
                        .keyboardType(.numberPad)
                }
                
                if showingValidationErrors && !validationErrors.isEmpty {
                    Section(header: Text("Validation Errors")) {
                        ForEach(validationErrors, id: \.self) { error in
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Add User")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveUser()
                    }
                    .disabled(name.isEmpty || email.isEmpty || age.isEmpty)
                }
            }
        }
    }
    
    private func saveUser() {
        let validation = userService.validateUser(name: name, email: email, age: age)
        
        if validation.isValid {
            let newUser = User(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                age: Int(age) ?? 0
            )
            
            userService.addUser(newUser)
            dismiss()
        } else {
            validationErrors = validation.errors
            showingValidationErrors = true
        }
    }
}

#Preview {
    AddUserView(userService: UserService())
}
