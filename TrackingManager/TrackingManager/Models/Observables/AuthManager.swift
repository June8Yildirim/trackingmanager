//
////
////  SelectedDate.swift
////  AssignmentManager
////
////  Created by Cuneyt Yildirim on 2025-08-14.
////
//import SwiftUI
//import Foundation
//import Observation
//import Security
//import CoreData
//import CommonCrypto
//import CoreData
//import CryptoKit
//
//
//@Observable
//final class AuthManager {
//    private let keychain = KeychainManager.shared
//    private let account = "userAuthToken"
//    
//    var isAuthenticated: Bool = false
//    var isLoading: Bool = false
//    var error: Error?
////    var authUser: User?
//    
//    private let viewContext: NSManagedObjectContext
//    
//    init(viewContext: NSManagedObjectContext) {
//        self.viewContext = viewContext
//        checkAuthStatus()
//    }
//    
//    // MARK: - Auth Status
//    func checkAuthStatus() {
//        // First check if we have a valid token
//        if let token = try? keychain.get(account: account) {
//            // If we have a token, verify it and fetch user
//            fetchUserFromToken(token)
//        } else {
//            isAuthenticated = false
//        }
//    }
//    
//    private func fetchUserFromToken(_ token: String) {
//        // In a real app, you would validate the token with your backend
//        // For this example, we'll just fetch the user from Core Data
//        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
//        fetchRequest.predicate = NSPredicate(format: "id == %@", token)
//        
//        do {
//            let users = try viewContext.fetch(fetchRequest)
//            if let user = users.first {
//                authUser = user
//                isAuthenticated = true
//            } else {
//                isAuthenticated = false
//                try? keychain.delete(account: account) // Clean up invalid token
//            }
//        } catch {
//            isAuthenticated = false
//            self.error = error
//        }
//    }
//    
//    // MARK: - Signup
//    func signup(
//        username: String,
//        password: String,
//        email: String,
//        color: String
//    ) async throws   {
//        isLoading = true
//        defer { isLoading = false }
//        
//        // Check if user already exists
//        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
//        fetchRequest.predicate = NSPredicate(format: "email == %@", email)
//        
//        let existingUsers = try viewContext.fetch(fetchRequest)
//        guard existingUsers.isEmpty else {
//            throw AuthError.userAlreadyExists
//        }
//        
//        let salt = try generateSalt()
//        let hashedPassword = hashPassword(password, salt: salt)
//        
//        let newUser = User(context: viewContext)
//        newUser.name = username
//        newUser.password = hashedPassword
//        newUser.salt = salt
//        newUser.email = email
//        newUser.color = color
//        newUser.createdAt = Date()
//        newUser.id = UUID()
//        
//        try viewContext.save()
//        
//        // Generate a token (in real app, this would come from your backend)
//        let token = newUser.id?.uuidString ?? UUID().uuidString
//        try keychain.save(token, account: account)
//        
//        authUser = newUser
//        isAuthenticated = true
//    }
//    
//    // MARK: - Signin
//    func signin(email: String, password: String) async throws   {
//        isLoading = true
//        defer { isLoading = false }
//        
//        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
//        fetchRequest.predicate = NSPredicate(format: "email == %@", email)
//        
//        let users = try viewContext.fetch(fetchRequest)
//        guard let user = users.first else {
//            throw AuthError.userNotFound
//        }
//        
//        let isValid = verifyPassword(
//            password,
//            hashedPassword: user.password ?? "",
//            salt: user.salt ?? Data()
//        )
//        
//        guard isValid else {
//            throw AuthError.invalidCredentials
//        }
//        
//        // Generate a token (in real app, this would come from your backend)
//        let token = user.id?.uuidString ?? UUID().uuidString
//        try keychain.save(token, account: account)
//        
//        authUser = user
//        isAuthenticated = true
//   
//    }
//    
//    // MARK: - Logout
//    func logout() {
//        do {
//            try keychain.delete(account: account)
//            authUser = nil
//            isAuthenticated = false
//        } catch {
//            self.error = error
//        }
//    }
//    
//    // MARK: - Password Utilities
//    private func generateSalt() throws -> Data {
//        var salt = Data(count: 32)
//        let result = salt.withUnsafeMutableBytes {
//            SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!)
//        }
//        
//        guard result == errSecSuccess else {
//            throw AuthError.saltGenerationFailed
//        }
//        
//        return salt
//    }
//    
//    private func hashPassword(_ password: String, salt: Data) -> String {
//        // In a real app, use proper key derivation like PBKDF2
//        let passwordData = Data(password.utf8)
//        var combined = Data()
//        combined.append(salt)
//        combined.append(passwordData)
//        return combined.base64EncodedString()
//    }
//    
//    private func verifyPassword(
//        _ password: String,
//        hashedPassword: String,
//        salt: Data
//    ) -> Bool {
//        let newHash = hashPassword(password, salt: salt)
//        return newHash == hashedPassword
//    }
//    
//    // MARK: - Error Types
//    enum AuthError: Error {
//        case userAlreadyExists
//        case userNotFound
//        case invalidCredentials
//        case saltGenerationFailed
//    }
//}
// 
//// Extension to convert Data to bytes
//extension Data {
//    var bytes: [UInt8] {
//        return [UInt8](self)
//    }
//}
