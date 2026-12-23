//
//  CardView.swift
//  BytePal
//
//  Created by may on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Old card of the home screen with a picture, a text and a button, plus the line used on the login screen.
// Only the commented HomeView still uses ButtonCard.
import SwiftUI

// type decides where the button goes, the other values are the texts and the picture
struct ButtonCard: View {
    var type: String
    var title: String
    var image: String
    var text: String
    var buttonText: String
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    @State var isShowingIAPView: Bool = false
    @State var isShowingChatView: Bool = false
    
    // Opening the subscriptions for the "typing" card and the chat for the two others
    func updateView(type: String) {
        switch type {
            case "typing":
                self.isShowingIAPView = true
            case "female user", "BytePal":
                self.isShowingChatView = true
            default:
                print("Error")
        }
    }
    
    var body: some View {
        // White card of 300 x 160 points
        ZStack {
            Rectangle()
                .fill(Color(UIColor.white))
                .frame(width: 300, height: 160)
                .cornerRadius(10)
                .shadow(radius: 3)
            HStack {
                    Image(image)
                        .resizable()
                        .frame(width: 72,height: 72)
                    VStack {
                        Text(title)
                            .font(.custom(fontStyle, size: 18))
                            .padding(16)
                        Text(text)
                            .lineLimit(nil)
                            .font(.custom(fontStyle, size: 16))
                        Button(action: {
                            self.updateView(type: self.type)
                        }){
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(convertHextoRGB(hexColor: greenColor))
                                    .frame(width: 200, height: 32)
                                Text(buttonText)
                                    .font(.custom(fontStyle, size: 16))
                                    .foregroundColor(Color(UIColor.white))
                            }
                        }
                    }
                // Invisible links, they open the page when the flag becomes true
                NavigationLink(destination: IAPView(productsStore: ProductsStore.shared, viewModel: .init()).environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate), isActive: self.$isShowingIAPView){EmptyView()}
                NavigationLink(destination: ChatView().environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate), isActive: self.$isShowingChatView){EmptyView()}
            }
                .padding(16)
        }
        .padding(16)
    }
}

// Black horizontal line. It has the same name as the Divider of SwiftUI and replaces it in this app
struct Divider: View {
    var body: some View {
        Rectangle()
            .fill(Color(UIColor.black))
            .frame(width: 300, height: 1)
            .shadow(color: Color(UIColor.black).opacity(0.04), radius: 3, x: 3, y: 3)
    }
}

// Preview for Xcode only
struct Card_Previews: PreviewProvider {
    static var previews: some View {
        /*@START_MENU_TOKEN@*/Text("Hello, World!")/*@END_MENU_TOKEN@*/
    }
}
