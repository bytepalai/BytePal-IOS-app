//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//


// Adds the window to the SwiftUI environment, Sign in with Apple needs it.
// The value must be set with .environment in SceneDelegate.swift, which is not done yet.
import UIKit
import SwiftUI

// The window is nil by default
struct WindowKey: EnvironmentKey {
  // Weak so the environment does not keep the window alive
  struct Value {
    weak var value: UIWindow?
  }
  
  static let defaultValue: Value = .init(value: nil)
}

// Lets a view read it with @Environment(\.window)
extension EnvironmentValues {
  var window: UIWindow? {
    get { return self[WindowKey.self].value }
    set { self[WindowKey.self] = .init(value: newValue) }
  }
}
