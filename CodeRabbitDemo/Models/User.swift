//
//  User.swift
//  CodeRabbitDemo
//
//  Created by Berkay Çetinkaya on 16.10.2025.
//

import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var age: Int
    var isActive: Bool
    var createdAt: Date
    
    init(name: String, email: String, age: Int) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.age = age
        self.isActive = true
        self.createdAt = Date()
    }
    
    // MARK: - Validation Methods
    func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    func isAdult() -> Bool {
        return age >= 18
    }
    
    // MARK: - Computed Properties
    var displayName: String {
        return name.isEmpty ? "Unknown User" : name
    }
    
    var ageGroup: String {
        switch age {
        case 0..<13:
            return "Child"
        case 13..<18:
            return "Teenager"
        case 18..<65:
            return "Adult"
        default:
            return "Senior"
        }
    }
}

// MARK: - User Extensions
extension User {
    static let sampleUsers = [
        User(name: "John Doe", email: "john@example.com", age: 25),
        User(name: "Jane Smith", email: "jane@example.com", age: 30),
        User(name: "Bob Johnson", email: "bob@example.com", age: 17)
    ]
}
