//
//  LoginModel.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Texts and state for the login screen, used by LoginView.swift.
import Foundation

// Navigation state of the login. LoginView creates it but uses its own isShowingChatView
class LoginViewModel: ObservableObject {
    @Published var isShowingChatView: Bool = false
}
