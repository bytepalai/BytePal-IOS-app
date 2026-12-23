//
//  PasswordView.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Empty page with the word Password, not used.
import SwiftUI

// Placeholder view
struct PasswordView: View {
    var body: some View {
        Text("Password")
            .font(.custom(fontStyle, size: 42))
    }
}

// Preview for Xcode only
struct PasswordView_Previews: PreviewProvider {
    static var previews: some View {
        PasswordView()
    }
}
