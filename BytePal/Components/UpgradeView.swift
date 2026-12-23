//
//  UpgradeView.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Empty page with the word Upgrade, no screen uses it.
import SwiftUI

// Placeholder view
struct UpgradeView: View {
    var body: some View {
        Text("Upgrade")
            .font(.custom(fontStyle, size: 42))
    }
}

// Preview for Xcode only
struct UpgradeView_Previews: PreviewProvider {
    static var previews: some View {
        UpgradeView()
    }
}
