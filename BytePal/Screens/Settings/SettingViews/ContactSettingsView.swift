//
//  ContactView.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Contact page, only shows the word Contact for now. Linked by SettingsNavigation in Navigation.swift.
import SwiftUI

// Empty page to fill
struct ContactSettingsView: View {
    var body: some View {
        Text("Contact")
            .font(.custom(fontStyle, size: 42))
    }
}

// Preview for Xcode only
struct ContactSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        ContactSettingsView()
    }
}
