//
//  HomeMessageCell.swift
//  BytePal
//
//  Created by may on 10/23/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import SwiftUI
import CoreData


// Card with one message, green for the user and light green for BytePal
struct HomeMessageCell: View {
    @Binding var rootViewIsActive: Bool
    @Binding var isHiddenHomeView: Bool
    @Binding var isHiddenIAPView: Bool
    var messageCreator: messagecreater
    
    var body: some View {
        
        Group{
            switch messageCreator {
            
            case .user:
                    // User: text on the left, picture on the right, and the card comes from the right side
                    HStack {
                        Spacer(minLength: 40)
                        HStack {
                            
                            MessageBodyTexts(
                                messageCreator: self.messageCreator,
                                rootViewIsActive: self.$rootViewIsActive,
                                isHiddenHomeView: self.$isHiddenHomeView,
                                isHiddenIAPView: self.$isHiddenIAPView
                            )
                            
                            HomeMessageCellImage(messageCreator: messageCreator)
                                .padding(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 0))
                        }
                        .padding()
                        .background(getBackgroundColor(accordingTo: messageCreator))
                        .cornerRadius(30)
                    }
                    .transition(.move(edge: .trailing))
                
            case .bytePal:
                // BytePal: picture on the left, and the card comes from the left side
                HStack {
                    HStack {
                        HomeMessageCellImage(messageCreator: messageCreator)
                            .padding(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 8))
                        MessageBodyTexts(
                            messageCreator: messageCreator,
                            rootViewIsActive: self.$rootViewIsActive,
                            isHiddenHomeView: self.$isHiddenHomeView,
                            isHiddenIAPView: self.$isHiddenIAPView
                        )
                    }
                    .padding()
                    .background(getBackgroundColor(accordingTo: messageCreator))
                    .cornerRadius(30)
                    Spacer(minLength: 40)
                }
                .transition(.move(edge: .leading))
            }
        }
        .animation(.interpolatingSpring(stiffness: 30, damping: 8))
        .padding()
    }
    
    // Who wrote the message, with the text attached
    enum messagecreater {
        case user(message: String)
        case bytePal(message: String)
        
        
        
        // Title of the card
        var title: String {
            switch self {
            case .user:
                return "Your last mesage"
            case .bytePal:
                return "BytePal's last message"
            }
        }
        
        // Text of the card
        var message: String {
            switch self {
            case .user(let message):
                return message
            case .bytePal(let message):
                return message
            }
        }
    }
    
    // Green for the user, light green for BytePal
    private func getBackgroundColor(accordingTo messageCreator: messagecreater) -> Color {
        switch messageCreator {
        
        case .user(message: _):
            return .appGreen
            
        case .bytePal(message: _):
            return .appLightGreen2
        }
    }
}

//struct HomeMessageCell_Previews: PreviewProvider {
//    
//    static var previews: some View {
//        Group {
//            HomeMessageCell(messageCreator: .user(message: "hi I am user"), rootViewIsActive: self.$rootViewIsActive)
//            HomeMessageCell(messageCreator: .bytePal(message: "hi I am BytePal"), rootViewIsActive: self.$rootViewIsActive)
//        }
//    }
//}

//MARK: Sub views
// Title, text and arrow inside the card
struct MessageBodyTexts: View {
    var messageCreator: HomeMessageCell.messagecreater
    @Binding var rootViewIsActive: Bool
    @Binding var isHiddenHomeView: Bool
    @Binding var isHiddenIAPView: Bool
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreData: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @State var isShowingChatView: Bool = false
    
    
    var body: some View {
        VStack(alignment: getAlignment(from: messageCreator)) {
            Text(messageCreator.title)
                .foregroundColor(getMessageTitleColor(acordingTo: messageCreator))
                .fontWeight(.bold)
            Text(messageCreator.message)
                .font(title2Custom)
                .fontWeight(.semibold)
                .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                .truncationMode(.tail)
                .fixedSize(horizontal: false, vertical: true)
            
            //here we have given explicit animation so that parents animation will not work here
            Button(action: {
                self.isHiddenHomeView = true
                self.isHiddenIAPView = false
            }){
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title)
                    .animation(
                        Animation.interpolatingSpring(stiffness: 50, damping: 10, initialVelocity: 0)
                    )
            }
            NavigationLink(destination: ChatView(rootViewIsActive: self.$rootViewIsActive).environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages)){EmptyView()}
                    .isDetailLink(false)
        }
        .foregroundColor(getFontColor(acordingTo: messageCreator) )
    }
    
    //MARK: Constants and methods
    // Left alignment for both, written as a switch so it can be changed for one of them
    func getAlignment(from messageCreator: HomeMessageCell.messagecreater) -> HorizontalAlignment {
        
        switch messageCreator {
        
        //chage if needed
        case .user(message: _):
            return .leading
            
        case .bytePal(message: _):
            return .leading
        }
    }
    
    // White on the green card, black on the light one
    private func getFontColor(acordingTo messageCreator: HomeMessageCell.messagecreater) -> Color {
        switch messageCreator {
        
        case .user(message: _):
            return .white
            
        case .bytePal(message: _):
            return .appFontColorBlack
            
        }
    }
    
    // Color of the title
    private func getMessageTitleColor(acordingTo messageCreator: HomeMessageCell.messagecreater) -> Color{
        switch messageCreator {
        
        case .user(message: _):
            return .appTransparentGray
            
        case .bytePal(message: _):
            return .gray
            
        }
    }
}

// Picture on the side of the text
struct HomeMessageCellImage: View {
    var messageCreator: HomeMessageCell.messagecreater

    var body: some View {
        
        VStack {
            getImage(releventTo: messageCreator)
                .resizable()
                .aspectRatio(1, contentMode: .fit)
                .frame(width: 100, alignment: .top)
            Spacer()
        }
        
    }

    // Picture of the user or of BytePal
    private func getImage(releventTo messageCreator: HomeMessageCell.messagecreater) -> Image {
        
        switch messageCreator {
            //chage if needed
            case .user(message: _):
                return Image("homePerson")
                
            case .bytePal(message: _):
                return Image("homeRobot")
        }
        
    }
    
}
    



