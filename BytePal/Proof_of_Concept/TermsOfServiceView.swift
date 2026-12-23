//
//  TermsOfServiceView.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Empty page with the words Terms of Service, not used. The real one is the web page in SettingsModel.swift.
import SwiftUI

// Placeholder view
struct TermsOfServiceView: View {
    var body: some View {
        Text("Terms of Service")
            .font(.custom(fontStyle, size: 42))
    }
}

// Preview for Xcode only
struct TermsOfServiceView_Previews: PreviewProvider {
    static var previews: some View {
        TermsOfServiceView()
    }
}
