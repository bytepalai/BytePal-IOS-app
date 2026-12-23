//
//  AppleLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Placeholder of the Apple login tutorial. The real call is in AppleLoginButtonView.swift.
import Foundation

// Called by AppleLoginDelegateBP.swift
struct WebApi {
  // Always returns true, the two Apple tokens are received here but go nowhere
  static func Register(user: UserData, identityToken: Data?, authorizationCode: Data?) throws -> Bool {
    return true
  }
}
