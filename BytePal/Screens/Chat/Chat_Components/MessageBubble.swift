//
//  MessageBubble.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// One colored bubble with the text of a message, used by MessageView.swift.
import SwiftUI

// Message bubble
struct MessageBubble: View {
    
    // Arguments
    
    //// Message text
    var message: String
    
    //// Indicates if the message is the curent user or chatbot
    // True for a message of the user, false for a message of BytePal
    var isCurrentUser: Bool
    
    var body: some View {
        Text(message)
            .padding(12)
            // Teal for the user, light gray for BytePal
            .background(isCurrentUser ? convertHextoRGB(hexColor: greenColor) : convertHextoRGB(hexColor: "ccd6d3"))
            .foregroundColor(isCurrentUser ? Color.white : Color.black)
            .cornerRadius(15)
            .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.33), radius: 3, x: 3, y: 7)
            .font(.custom(fontStyle, size:18))
    }
}

// Preview for Xcode only
struct MessageBubble_Previews: PreviewProvider {
    static var previews: some View {
        MessageBubble(message:"Good, morning BytePal",isCurrentUser:true)
        MessageBubble(message:"Good, morning to you to John",isCurrentUser:false)
    }
}
