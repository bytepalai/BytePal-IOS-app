//
//  LoginModel.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Texts and state for the login screen, used by LoginView.swift.
import Foundation

// Texts used for the last messages when the phone has no chat history yet
let userNoMessages: String = "Start a conversation with BytePal."
let chatbotNoMessages: String = "I can't wait to talk to you."

// Navigation state of the login. LoginView creates it but uses its own isShowingChatView
class LoginViewModel: ObservableObject {
    @Published var isShowingChatView: Bool = false
}
