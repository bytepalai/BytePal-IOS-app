//
//  ChatView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Chat screen: logo bar at the top, then the messages, the text field and the navigation bar.
// Opened by LoginView.swift, SignupView.swift and the navigation bar.
import Foundation
import SwiftUI
import Speech
import Combine
import CoreData
import GoogleSignIn
import FBSDKLoginKit



// Puts UserBar above MessageHistory, all the chat logic is in MessageHistory.swift
struct ChatView: View {
    var body: some View {
        GeometryReader{ geometry  in
            VStack{
                UserBar()
                VStack {
                    MessageHistory()
                        .edgesIgnoringSafeArea(.bottom)
                }
                // 700 points high whatever the phone, so the bottom is cut on small screens
                .frame(width: geometry.size.width, height: 700)
            }
                
        }
            // No back button, the user leaves with the logout in the settings
            .navigationBarBackButtonHidden(true)
    }
}

#if DEBUG
// Preview for Xcode only
struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView()
    }
}
#endif
