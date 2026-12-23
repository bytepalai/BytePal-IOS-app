//
//  Home.swift
//  BytePal
//
//  Created by may on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Home screen with the logo, the messages left and the last messages. Opened from the navigation bar.
// The number comes from /messages_left and the messages from the shared list.
import SwiftUI

// The page and the bar at the bottom, the parts are in the views below
struct HomeView: View {
    var userID: String?
    let width: CGFloat?
    let height: CGFloat?
    var number: NumberController = NumberController()
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @Binding var rootViewIsActive: Bool
    @Binding var isHiddenHomeView: Bool
    @Binding var isHiddenIAPView: Bool
    @Binding var isHiddenChatView: Bool
    @Binding var isHiddenAccountSettingsView: Bool
    
    //  Attributes Cards
    // Texts of the old cards, filled by updateHomeViewCards but not displayed
    @State var homeViewCardAttributes: [String: [String: String]] = [
        "typing":
                [
                    "title": "",
                    "image": "typing",
                    "text": "",
                    "buttonText": "Upgrade"
                ],
        "female user":
                [
                    "title": "Last message sent",
                    "image": "female user",
                    "text": "",
                    "buttonText": "Continue"
                ],
        "BytePal":
                [
                    "title": "Last message sent by BytePal",
                    "image": "BytePal",
                    "text": "",
                    "buttonText": "Continue"
                ]
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack{
                VStack {
                    ScrollView {
                        VStack {
                            CompanyLogo()
                            UpgradeButton(
                                userID: self.userID,
                                rootViewIsActive: self.$rootViewIsActive,
                                isHiddenHomeView: self.$isHiddenHomeView,
                                isHiddenIAPView: self.$isHiddenIAPView
                            )
                            MessageCellScrollView(
                                rootViewIsActive: self.$rootViewIsActive,
                                isHiddenHomeView: self.$isHiddenHomeView,
                                isHiddenChatView: self.$isHiddenChatView
                            )
                        }
                    }
                }
                VStack {
                    Spacer()
                    NavigationBar(
                        width: width!,
                        height: height!*0.10,
                        color: Color(UIColor.systemGray3),
                        rootViewIsActive: self.$rootViewIsActive,
                        isHiddenHomeView: self.$isHiddenHomeView,
                        isHiddenChatView: self.$isHiddenChatView,
                        isHiddenAccountSettingsView: self.$isHiddenAccountSettingsView
                    )
                    
                }
            }
        }
            .edgesIgnoringSafeArea(.bottom)
            .onAppear(perform: {
                // Set current view
                userInformation.currentView = "Home"
            })
    }
    
    // Filling the texts of the old cards with the messages left and the last two messages. Not called now
    func updateHomeViewCards(attributes: [String: [String: String]]) -> [String: [String: String]] {
        var mutatedAttributes = attributes
        
        if self.messages.list.count != 0 {
            // Index 0 is the newest message. Crashes when there is only one message in the list
            let lastUserMessageIndex: Int = 1
            let lastChatbotMessageIndex: Int = 0
            let messagesLeft: String = self.messages.getMessagesLeft(userID: self.userInformation.id)
            let lastUserMessage: String = self.messages.list[lastUserMessageIndex]["content"] as? String ?? ""
            let lastChatbotMessage: String = self.messages.list[lastChatbotMessageIndex]["content"] as? String ?? ""
            
            mutatedAttributes["typing"]!["text"] = messagesLeft
            mutatedAttributes["female user"]!["text"] = lastUserMessage
            mutatedAttributes["BytePal"]!["text"] = lastChatbotMessage
        }
        else {
            mutatedAttributes["typing"]!["text"] = self.messages.getMessagesLeft(userID: self.userInformation.id)
            mutatedAttributes["female user"]!["text"] = "No messages sent to BytePal"
            mutatedAttributes["BytePal"]!["text"] = "No messages receviec from BytePal"
        }
        return mutatedAttributes
    }
    
}

// Logo and name of the app
struct CompanyLogo: View {
    @EnvironmentObject var deviceInfo: DeviceInfo
    let height: CGFloat = 75
    
    var body: some View {
        HStack {
            Image("logo")
                .resizable()
                .aspectRatio(1, contentMode: .fit)
                .frame(height: height, alignment: .center)
            
            Text("BytePal")
                .fontWeight(.bold)
                // The text is 75% of the height of the logo
                .font(Font.system(size: height * 0.75))
                .foregroundColor(.appFontColorBlack)
        }
        .onAppear(perform: {
            self.deviceInfo.setDeviceGroup()
        })
    }
    
}

// Messages left and the button to buy a subscription
struct UpgradeButton: View {
    var userID: String?
    @Binding var rootViewIsActive: Bool
    @Binding var isHiddenHomeView: Bool
    @Binding var isHiddenIAPView: Bool
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
//    @State var isShowingIAPView: Bool = false
    @State var messagesLeftAmount: String = ""
    @State var isShowingPurchaseView: Bool = false
    
    
    var body: some View {
        Group {
                HStack {
                    Spacer()
                    VStack {
                        Text("Messages left")
                            .bold()
                        Text(messagesLeftAmount)
                            .bold()
                        Button(action: {
                            self.isShowingPurchaseView.toggle()
                        }) {
                            Text("Upgrade")
                                .font(.title)
                                .foregroundColor(.appGreen)
                                .fontWeight(.bold)
                                .padding(EdgeInsets(top: 8, leading: 0, bottom: 0, trailing: 0))
                        }
                            .sheet(
                                isPresented: self.$isShowingPurchaseView,
                                content: {
                                    PurchaseView(userID: self.userInformation.id)
                                }
                            )
                    }
                        .font(title2Custom)
                        .foregroundColor(.gray)
                    Spacer()
                }
                    .padding()
                    .background(Color.appLightGray)
                    .cornerRadius(10)
                    .shadow(color: .appGreen, radius: 1, x: 0, y: 0)
                    .padding()
            
                // Navigation Link IAP View
            
//                NavigationLink(
//                    destination: IAPView(productsStore: ProductsStore.shared, viewModel: .init(), rootViewIsActive: self.$rootViewIsActive).environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages)){EmptyView()}
        }
            .onAppear(perform: {
                print("------ messages left \(self.userID ?? "Error: user ID not set")")
                // Blocks the page until the server answers
                messagesLeftAmount = self.messages.getMessagesLeft(userID: self.userID ?? "Error: user ID not set")
            })
    }
}

// Last message of the user and last answer of BytePal
struct MessageCellScrollView: View {
    @Binding var rootViewIsActive: Bool
    @Binding var isHiddenHomeView: Bool
    @Binding var isHiddenChatView: Bool
    @State var userCellAppear: Bool = false
    @State var bytePalCellAppear: Bool = false
    @EnvironmentObject var messages: Messages
    
    var body: some View {
        ScrollView {
            VStack {
                if self.messages.list.count != 0 {
                    HomeMessageCell(
                        rootViewIsActive: self.$rootViewIsActive,
                        isHiddenHomeView: self.$isHiddenHomeView,
                        isHiddenIAPView: self.$isHiddenChatView,
                        messageCreator: .user(
                            // Crashes when there is only one message in the list
                            message: self.messages.list[1]["content"] as! String))
                    HomeMessageCell(
                        rootViewIsActive: self.$rootViewIsActive,
                        isHiddenHomeView: self.$isHiddenHomeView,
                        isHiddenIAPView: self.$isHiddenChatView,
                        messageCreator: .bytePal(
                            message: self.messages.list[0]["content"] as! String))
                } else {
                    HomeMessageCell(
                        rootViewIsActive: self.$rootViewIsActive,
                        isHiddenHomeView: self.$isHiddenHomeView,
                        isHiddenIAPView: self.$isHiddenChatView,
                        messageCreator: .user(message: "No messages sent to BytePal")
                    )
                    HomeMessageCell(
                        rootViewIsActive: self.$rootViewIsActive,
                        isHiddenHomeView: self.$isHiddenHomeView,
                        isHiddenIAPView: self.$isHiddenChatView,
                        messageCreator: .bytePal(message: "No messages received from BytePal")
                    )
                }
                
            }
        }
    }
}

//struct HomeView: View {
//    var number: NumberController = NumberController()
//    @EnvironmentObject var messages: Messages
//    @EnvironmentObject var userInformation: UserInformation
//
//    //  Attributes Cards
//    @State var homeViewCardAttributes: [String: [String: String]] = [
//        "typing":
//                [
//                    "title": "Messages",
//                    "image": "typing",
//                    "text": "",
//                    "buttonText": "Upgrade"
//                ],
//        "female user":
//                [
//                    "title": "Last message sent",
//                    "image": "female user",
//                    "text": "",
//                    "buttonText": "Continue"
//                ],
//        "BytePal":
//                [
//                    "title": "Last message sent by BytePal",
//                    "image": "BytePal",
//                    "text": "",
//                    "buttonText": "Continue"
//                ]
//    ]
//
////    func updateLastMesasge() {
////        let numberMessages: Int = self.messages.list.count
////        self.messages.lastMessages[0] = self.messages.list[numberMessages-2]
////        self.messages.lastMessages[1] = self.messages.list[numberMessages-1]
////    }
//
//    var body: some View {
//        GeometryReader { geometry in
//            ZStack {
//                VStack {
//                    HStack {
//                        Image("logo")
//                            .resizable()
//                            .frame(width: 60, height: 60)
//                            .fixedSize()
//                        Text("BytePal")
//                            .font(.custom(fontStyle, size: 28))
//                    }
//                        .padding(16)
//                        .zIndex(2)
//                        .opacity(80)
//                    ScrollView {
//                        ForEach((0 ..< homeViewCardType.count), id: \.self) { i in
//                            ButtonCard(
//                                type: homeViewCardType[i],
//                                title: self.homeViewCardAttributes[homeViewCardType[i]]?["title"] ?? "error",
//                                image: self.homeViewCardAttributes[homeViewCardType[i]]?["image"] ?? "error",
//                                text: self.homeViewCardAttributes[homeViewCardType[i]]?["text"] ?? "error",
//                                buttonText: self.homeViewCardAttributes[homeViewCardType[i]]?["buttonText"] ?? "error"
//                            )
//                        }
//                    }
//                        .frame(width: geometry.size.width, height: 640)
//                        .onAppear(perform: {
//                            self.homeViewCardAttributes = self.updateHomeViewCards(attributes: self.homeViewCardAttributes)
//                    })
//                        .zIndex(0)
//                    Spacer(minLength: CGFloat(40))
//                    NavigationBar()
//                        .zIndex(1)
//                    Spacer(minLength: CGFloat(96))
//                }
//            }
//                .navigationBarBackButtonHidden(true)
//        }
//    }
//}

//struct Home_Previews: PreviewProvider {
//    static var previews: some View {
//        HomeView()
//    }
//}
