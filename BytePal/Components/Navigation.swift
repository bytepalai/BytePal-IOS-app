//
//  Navigation.swift
//  BytePal
//
//  Created by may on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Navigation bar at the bottom of the chat, with the home, chat and settings buttons.
// Used by MessageHistory.swift.
import SwiftUI

// Old links to the account and contact pages, no screen uses it for now
struct SettingsNavigation: View {
    var body: some View {
        HStack {
            NavigationLink(destination: AccountSettingsView()) {
                Text("Account")
                    .font(.custom(fontStyle, size: 24))
                    .foregroundColor(convertHextoRGB(hexColor: blueColor))
                    .underline()
                    .padding(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
            }
            NavigationLink(destination: ContactSettingsView()) {
                Text("Contact")
                    .font(.custom(fontStyle, size: 24))
                    .foregroundColor(convertHextoRGB(hexColor: blueColor))
                    .padding(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
            }
        }
            .padding(EdgeInsets(top: 64, leading: 64, bottom: 32, trailing: 0))
    }
}

// Bar with the three icons
struct NavigationBar: View {
    // Needed to pass the shared objects to the next page
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    
    var body: some View {
        GeometryReader { geometry in
            HStack {
                // Each tap pushes a new page on top of the current one, so the stack of pages keeps growing
                NavigationLink(destination: HomeView().environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate)){
                    Image(systemName: "house.fill")
                        .font(.system(size: 34))
                        .foregroundColor(convertHextoRGB(hexColor: "EAEEED"))
                        .padding(EdgeInsets(top: 0, leading: 0, bottom: 32, trailing: 64))
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.48), radius: 3, x: 3, y: 7)
                }
                NavigationLink(destination: ChatView().environment(\.managedObjectContext, moc).environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate)){
                    Image(systemName: "bubble.left.fill")
                        .font(.system(size: 34))
                        .foregroundColor(convertHextoRGB(hexColor: "EAEEED"))
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.48), radius: 3, x: 3, y: 7)
                        .padding(EdgeInsets(top: 6, leading: 0, bottom: 32, trailing: 0))
                }
                // Settings button
                NavigationLink(destination: AccountSettingsView().environment(\.managedObjectContext, moc).environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate)){
                    Image(systemName: "person.fill")
                        .font(.system(size: 34))
                        .foregroundColor(convertHextoRGB(hexColor: "EAEEED"))
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.48), radius: 3, x: 3, y: 7)
                        .padding(EdgeInsets(top: 0, leading: 64, bottom: 32, trailing: 0))
                }
                    .edgesIgnoringSafeArea(.bottom)

            }
                .edgesIgnoringSafeArea(.bottom)
                // 104 points high
                .frame(width: geometry.size.width, height: 104
            )
                .background(convertHextoRGB(hexColor: "9FA7A3"))
                .shadow(radius: 1)
        }
    }
}
