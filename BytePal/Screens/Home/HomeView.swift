//
//  Home.swift
//  BytePal
//
//  Created by may on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Home screen with the logo, the messages left and the last messages. Opened from the navigation bar.
// The numbers and messages displayed are fixed texts for now.
import SwiftUI

// Cards with fixed texts, nothing is asked to the server on this branch
struct HomeView: View {
    var body: some View {
        VStack{
            HStack {
                Image("logo")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .fixedSize()
                Text("BytePal")
                    .font(.custom(fontStyle, size: 28))
            }
            VStack {
                ButtonCard(image: "bubble.left.fill", text: "You have 9,000 messages left", buttonText: "Upgrade")
                ButtonCard(image: "bubble.left.fill", text: "You have 9,000 messages left", buttonText: "Upgrade")
                ButtonCard(image: "bubble.left.fill", text: "You have 9,000 messages left", buttonText: "Upgrade")
            }
                .padding(16)
            NavigationBar()
        }
            .edgesIgnoringSafeArea(.bottom)
            .navigationBarBackButtonHidden(true)
    }
}

// Preview for Xcode only
struct Home_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
