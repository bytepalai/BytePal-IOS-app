//
//  HomeMessageCell.swift
//  BytePal
//
//  Created by may on 10/23/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Card of the home screen with the last message of the user or of BytePal. Used by HomeView.swift.
import SwiftUI

import SwiftUI


// messageCreator says who wrote the message and contains its text
struct HomeMessageCell: View {
    var messageCreator: messagecreater
    
    var body: some View {
        
        Group{
            switch messageCreator {
            
            case .user:
                    // User: text on the left, picture on the right, and the card comes from the right side
                    HStack {
                        Spacer(minLength: 40)
                        HStack {
                            MessageBodyTexts(messageCreator: messageCreator)
                            HomeMessageCellImage(messageCreator: messageCreator)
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
                        MessageBodyTexts(messageCreator: messageCreator)
                    }
                    .padding()
                    .background(getBackgroundColor(accordingTo: messageCreator))
                    .cornerRadius(30)
                    Spacer(minLength: 40)
                }
                .transition(.move(edge: .leading))
            }
        }
        .animation(.interpolatingSpring(stiffness: 30, damping: 8) )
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

// Preview for Xcode only
struct HomeMessageCell_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            HomeMessageCell(messageCreator: .user(message: "hi I am user"))
            HomeMessageCell(messageCreator: .bytePal(message: "hi I am BytePal"))
        }
    }
}

//MARK: Sub views
// Title, text and arrow inside the card
struct MessageBodyTexts: View {
    var messageCreator: HomeMessageCell.messagecreater
    
    var body: some View {
        VStack(alignment: getAlignment(from: messageCreator)) {
            Text(messageCreator.title)
                .foregroundColor(getMessageTitleColor(acordingTo: messageCreator))
                .fontWeight(.bold)
            // .title2 only exists from IOS 14, on IOS 13 the message and the arrow are not displayed
            if #available(iOS 14.0, *) {
                Text(messageCreator.message)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                    .truncationMode(.tail)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                // Fallback on earlier versions
            }
            if #available(iOS 14.0, *) {
                Text(Image(systemName: "arrow.right.circle.fill"))
                    .font(.title)
                    .animation(
                        Animation.interpolatingSpring(stiffness: 50, damping: 10, initialVelocity: 0)
                    )
            } else {
                // Fallback on earlier versions
            }
                //here we have given explicit animation so that parents animation will not work here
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
    
    // Person for the user, robot for BytePal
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


