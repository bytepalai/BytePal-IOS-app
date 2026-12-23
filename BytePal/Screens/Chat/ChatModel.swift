//
//  ChatModel.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Information about the logged in user, kept in RAM and shared by every screen.
// Created in SceneDelegate.swift, filled by LoginView.swift and SignupView.swift.
import Foundation

// Use this for mainting message history between views
// id is the user_id given by the BytePal server. It is the only thing that identifies the user in the calls
class UserInformation: ObservableObject {
    @Published var id: String = ""
    @Published var email: String = ""
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var fullName: String = ""
    @Published var messagesLeft: Int = 0
    @Published var isLoggedIn: Bool = false
    @Published var currentView: String = ""
}
