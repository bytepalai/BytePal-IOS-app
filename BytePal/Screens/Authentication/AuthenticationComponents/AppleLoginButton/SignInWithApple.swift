//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Official Apple button wrapped for SwiftUI. Not used, AppleLoginButtonView.swift draws its own.
import SwiftUI
import AuthenticationServices

// Wrap UIKit Apple Login View 
final class SignInWithApple: UIViewRepresentable {
  // Creates the button of Apple
  func makeUIView(context: Context) -> ASAuthorizationAppleIDButton {
    return ASAuthorizationAppleIDButton()
  }
  
  // Nothing to update
  func updateUIView(_ uiView: ASAuthorizationAppleIDButton, context: Context) {
  }
}
