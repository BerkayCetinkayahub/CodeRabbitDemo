//
//  UserService.swift
//  CodeRabbitDemo
//
//  Created by Berkay Çetinkaya on 16.10.2025.
//

import Foundation
import Combine

class UserService: ObservableObject {
    @Published var users: [User] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadUsers()
    }
    
    // MARK: - Public Methods
    func loadUsers() {
        isLoading = true
        errorMessage = nil
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.users = User.sampleUsers
            self?.isLoading = false
        }
    }
    
    func addUser(_ user: User) {
        // Potential issue: No validation before adding
        users.append(user)
        saveUsers()
    }
    
    func updateUser(_ user: User) {
        if let index = users.firstIndex(where: { $0.id == user.id }) {
            users[index] = user
            saveUsers()
        }
    }
    
    func deleteUser(_ user: User) {
        users.removeAll { $0.id == user.id }
        saveUsers()
    }
    
    func searchUsers(query: String) -> [User] {
        if query.isEmpty {
            return users
        }
        
        return users.filter { user in
            user.name.localizedCaseInsensitiveContains(query) ||
            user.email.localizedCaseInsensitiveContains(query)
        }
    }
    
    // MARK: - Private Methods
    private func saveUsers() {
        // In a real app, this would save to Core Data, UserDefaults, or a server
        // For demo purposes, we'll just print
        print("Saving \(users.count) users")
    }
    
    // MARK: - Data Validation
    func validateUser(name: String, email: String, age: String) -> (isValid: Bool, errors: [String]) {
        var errors: [String] = []
        
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Name cannot be empty")
        }
        
        if email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Email cannot be empty")
        } else if !isValidEmail(email) {
            errors.append("Invalid email format")
        }
        
        if let ageInt = Int(age) {
            if ageInt < 0 || ageInt > 150 {
                errors.append("Age must be between 0 and 150")
            }
        } else {
            errors.append("Age must be a valid number")
        }
        
        return (errors.isEmpty, errors)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}
