//
//  ButtonStyles.swift
//  BytePal
//
//  Created by Heshan Yodagama on 10/13/20.
//

// Two button styles used by the settings and subscription pages.
import SwiftUI

// Colored rectangle behind the text, with rounded corners when cornerRadious is given
struct TransparentBackgroundButtonStyle: ButtonStyle {
    // cornerRadious is in points, 0 gives square corners
    init(backgroundColor: Color,cornerRadious: CGFloat = 0) {
        self.backgroundColor = backgroundColor
        self.cornerRadious = cornerRadious
    }
    
    var backgroundColor: Color
    var cornerRadious: CGFloat
    
    // Draws the button, called by SwiftUI each time it is pressed or released
    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            Rectangle()
                .foregroundColor(backgroundColor)
                .opacity(0.8)
                .cornerRadius(cornerRadious)
            configuration.label
                // The text fades while the finger is on the button
                .opacity( configuration.isPressed ? 0.2:1)
        }
        
    }
    
}

// Button that takes the whole width of its parent
struct WidthStrechyBackgroundButtonStyle: ButtonStyle {
    var backgroundColor: Color
    
    // The two Spacer push the background to both sides
    func makeBody(configuration: Configuration) -> some View {
            HStack {
                Spacer()
                configuration.label
                    .opacity( configuration.isPressed ? 0.2:1)
                Spacer()
            }
            .background(backgroundColor)
    }
    
}
