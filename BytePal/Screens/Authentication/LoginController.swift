//
//  LoginController.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation
import SwiftUI
import FBSDKLoginKit
import GoogleSignIn
import CoreData
import Security

class BytePalAuth {
    // Gives the user_id, "Wrong email or password", or "" when the server did not answer
    func personalLogin (email: String, password: String, completion: @escaping (String) -> Void) {
        Networking().post("login", data: ["email": email, "password": password]) { text in
            completion(text == "Wrong Password" ? wrongPasswordMessage : Networking.userID(in: text))
        }
    }
    
    func facebookLogin (id: String, email: String, first_name: String, last_name: String, completion: @escaping (String) -> Void) {
        Networking().post("facebook", data: ["id": id, "email": email, "first_name": first_name, "last_name": last_name]) { text in
            completion(Networking.userID(in: text))
        }
    }
    
    // id is the idToken of Google
    func googleLogin (id: String, email: String, first_name: String, last_name: String, completion: @escaping (String) -> Void) {
        Networking().post("google", data: ["idToken": id, "email": email, "givenName": first_name, "familyName": last_name]) { text in
            completion(Networking.userID(in: text))
        }
    }
    
    // Creates the chatbot of a user. Gives false when the server did not answer, true when it is new or already there
    func createAgent (id: String, completion: @escaping (Bool) -> Void) {
        Networking().post("create_agent", data: ["user_id": id]) { text in
            completion(text != nil)
        }
    }
}

let wrongPasswordMessage: String = "Wrong email or password"

// Keeping one User row in Core Data and the same values in RAM. Used after each type of login.
// Before, each login added a row and the chat used the id of the last one, which can be another user
func saveUserInformation(id: String, email: String, firstName: String, lastName: String,
                         moc: NSManagedObjectContext, userInformation: UserInformation, messages: Messages) {
    let oldUsers: [User] = (try? moc.fetch(NSFetchRequest<User>(entityName: "User"))) ?? []
    // Another user logs in on this phone, he must not see the chat of the previous one
    if !oldUsers.isEmpty && UserIDStore.read() != id {
        clearMessages(moc: moc, messages: messages)
    }
    for oldUser in oldUsers {
        moc.delete(oldUser)
    }
    
    // Write user information to cache
    let userInformationCoreDataWrite: User = User(context: moc)
    userInformationCoreDataWrite.email = email
    userInformationCoreDataWrite.firstName = firstName
    userInformationCoreDataWrite.lastName = lastName
    try? moc.save()
    UserIDStore.save(id)
    
    // Write user information to RAM
    userInformation.id = id
    userInformation.email = email
    userInformation.firstName = firstName
    userInformation.lastName = lastName
    userInformation.fullName = firstName + " " + lastName
    
    // The purchases are saved on this user
    IAPManager.shared.userID = id
}

// Deleting the chat saved on this phone and the copy in RAM
func clearMessages(moc: NSManagedObjectContext, messages: Messages) {
    let oldMessages: [Message] = (try? moc.fetch(NSFetchRequest<Message>(entityName: "Message"))) ?? []
    for oldMessage in oldMessages {
        moc.delete(oldMessage)
    }
    try? moc.save()
    messages.list = [[String: Any]]()
    messages.lastMessages = [String]()
    messages.messagesLeft = -1
}

class SocialMediaAuth {
    func fbLogout() {
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
    }
    
    func GoogleLogout() {
        GIDSignIn.sharedInstance.signOut()
    }
    
    // Closes both sessions, a session that does not exist is ignored by the two libraries
    func logout() {
        self.fbLogout()
        self.GoogleLogout()
        UserIDStore.delete()
    }
}

class FBLogin: ObservableObject {
    @Published var isShowingChatView: Bool = false
}

class GoogleDelegate: ObservableObject {
    let bytepalAuth: BytePalAuth = BytePalAuth()
    @Published var userID: String = ""
    @Published var email: String = ""
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var signedIn: Bool = false
    
    // Opens the page of Google. Gives a text to display when it failed, nil when it worked or when the user closed the page
    func signIn(completion: @escaping (String?) -> Void) {
        let windows: [UIWindow] = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }
        guard let page = windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            completion(noAnswerMessage)
            return
        }
        GIDSignIn.sharedInstance.signIn(withPresenting: page) { result, error in
            if let error = error {
                let isClosedByUser: Bool = (error as? GIDSignInError)?.code == .canceled
                completion(isClosedByUser ? nil : noAnswerMessage)
                return
            }
            guard let user = result?.user, let idToken: String = user.idToken?.tokenString else {
                completion(noAnswerMessage)
                return
            }
            // A Google account can have no family name
            self.finish(idToken: idToken, email: user.profile?.email ?? "", givenName: user.profile?.givenName ?? "",
                        familyName: user.profile?.familyName ?? "", completion: completion)
        }
    }
    
    // Gets the BytePal user of this Google account, then his chatbot
    func finish(idToken: String, email: String, givenName: String, familyName: String, completion: @escaping (String?) -> Void) {
        bytepalAuth.googleLogin(id: idToken, email: email, first_name: givenName, last_name: familyName) { userID in
            if userID == "" {
                completion(noAnswerMessage)
                return
            }
            self.bytepalAuth.createAgent(id: userID) { _ in
                self.userID = userID
                self.email = email
                self.firstName = givenName
                self.lastName = familyName
                self.signedIn = true
                completion(nil)
            }
        }
    }
}

// Keeps the user_id in the Keychain of the phone
enum UserIDStore {
    
    // Copy in memory, so we don't read the Keychain for each call
    private static var current: String?
    private static let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "BytePal",
        kSecAttrAccount as String: "user_id"
    ]
    
    // Saving the user_id after a login
    static func save(_ userID: String) {
        current = userID
        // ThisDeviceOnly keeps it out of the backups
        let value: [String: Any] = [
            kSecValueData as String: Data(userID.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        var status = SecItemUpdate(query as CFDictionary, value as CFDictionary)
        if status == errSecItemNotFound {
            status = SecItemAdd(query.merging(value) { $1 } as CFDictionary, nil)
        }
        if status != errSecSuccess {
            print("Error: user_id not saved in the Keychain, status \(status)")
        }
    }
    
    // Returns the user_id, or nil when nobody is logged in
    static func read() -> String? {
        if let current = current { return current }
        var search = query
        search[kSecReturnData as String] = true
        var result: AnyObject?
        guard SecItemCopyMatching(search as CFDictionary, &result) == errSecSuccess, let data = result as? Data else { return nil }
        current = String(data: data, encoding: .utf8)
        return current
    }
    
    // Called at logout
    static func delete() {
        current = nil
        SecItemDelete(query as CFDictionary)
    }
}

// Returns the user_id of the logged in user, or nil. An older version kept it in Core Data, it is moved the first time
func readUserID(moc: NSManagedObjectContext) -> String? {
    let users: [User] = (try? moc.fetch(NSFetchRequest<User>(entityName: "User"))) ?? []
    // The Keychain is kept when the app is deleted, the rest is not. A new installation starts on the login page
    if users.isEmpty {
        UserIDStore.delete()
        return nil
    }
    if let id = UserIDStore.read() { return id }
    guard let old = users.last?.id, old != "" else { return nil }
    UserIDStore.save(old)
    users.forEach { $0.id = nil }
    try? moc.save()
    return old
}
