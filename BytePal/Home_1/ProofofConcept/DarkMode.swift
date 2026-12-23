//
//  DarkMode.swift
//  BytePal
//
//  Created by may on 10/30/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test page to read the dark mode of the phone, not used by the app.
import SwiftUI

// Displays Dark Mode or Light Mode
struct DarkMode: View {
    @Environment(\.colorScheme) var colorScheme
    var colorSchemeString: String = ""
    
    // The environment is not ready yet inside init, so the text here can be wrong
    init() {
        colorSchemeString = colorScheme == .dark ? "Dark Mode" : "Light Mode"
    }
    var body: some View {
        VStack() {
            Text("Color Scheme")
            Text("Type: \(colorSchemeString)")
        }
    }
}

struct DarkMode_Previews: PreviewProvider {
    static var previews: some View {
        DarkMode()
            .environment(\.colorScheme, .dark)
        
        DarkMode()
            .environment(\.colorScheme, .light)
    }
}
