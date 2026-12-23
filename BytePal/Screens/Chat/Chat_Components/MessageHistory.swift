//
//  MessageHistory.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

import Foundation
import SwiftUI
import Speech
import Combine
import CoreData

class Messages: ObservableObject {
    @Published var list: [[String: Any]] = [[String: Any]]()
    @Published var messagesLeft: Int = -1
    @Published var lastMessages: [String] = [String]()
}

struct MessageHistory: View{
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreData: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @State public var textFieldString: String = ""
    @State public var messageString: String = ""
    @State var TextForMultiLine: String =
        """
        """
    @State var keyboardIsUp: Bool = false
    
    init() {
        UITableView.appearance().tableFooterView = UIView()
        UITableView.appearance().separatorStyle = .none
    }
    
    // Runs on the main thread, because the text field, the list and moc belong to it
    func sendUserMessage() {
//      Save user message to cache
        let messageListCoreData = Message(context: self.moc)
        messageListCoreData.id = UUID()
        messageListCoreData.content = self.textFieldString
        messageListCoreData.isCurrentUser = true
        messageListCoreData.date = Date()
        try? self.moc.save()
        
//      Update message history with user message
        self.messages.list.insert(["id": UUID(), "content": self.textFieldString, "isCurrentUser": true], at: self.messages.list.startIndex)
        
//      Clear message box
        self.messageString = self.textFieldString
        self.textFieldString = ""
    }
    
    func sendChatbotMessage(message: String){
        // Alamofire does the call in the background and answers on the main thread
        MakeRequest.sendMessage(message: message, userID: self.userInformation.id, failure: {
            // Not saved in Core Data because BytePal did not say it
            self.messages.list.insert(["id": UUID(), "content": noAnswerMessage, "isCurrentUser": false], at: self.messages.list.startIndex)
        }){
            response1, response2 in
            Sounds.playSounds(soundfile: response2)
            
            //Save bot message to cache
            // The row is created only when there is an answer. An empty row crashed the app at the next launch
            let messageListCoreData = Message(context: self.moc)
            messageListCoreData.id = UUID()
            messageListCoreData.content = response1
            messageListCoreData.isCurrentUser = false
            messageListCoreData.date = Date()
            try? self.moc.save()
            
            self.messages.list.insert(["id": UUID(), "content": response1, "isCurrentUser": false], at: self.messages.list.startIndex)
        }
    }
    
    
    var body: some View {
        GeometryReader { geometry in
            VStack{
                
//              Render message history from bottom to top
                List {
                    ForEach((0 ..< self.messages.list.count), id: \.self) { i in
                        MessageView(id: self.messages.list[i]["id"] as! UUID, message: MessageInformation(content: self.messages.list[i]["content"] as! String, isCurrentUser: self.messages.list[i]["isCurrentUser"] as! Bool))
                            .rotationEffect(.radians(.pi))
                            .listRowSeparator(.hidden)
                    }
                }
                    // Since IOS 15 the list is drawn in a gray card with lines, the settings of init do not remove them
                    .listStyle(PlainListStyle())
                    .rotationEffect(.radians(.pi))
                    .frame(width: geometry.size.width, alignment: .bottom)
                
//              Message Bar
                HStack {
                    GeometryReader { geometry in
//                      Text Box with TTS Button
                        ZStack{
                            RoundedRectangle(cornerRadius: 25, style: .continuous)                                          // Text box border
                                .fill(convertHextoRGB(hexColor: "ffffff"))
                                .frame(width: geometry.size.width - 16 , height: 40)
                                .padding(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 0))
                                .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.33), radius: 4, x: 3, y: 3)
                            // Text box entry area
//                          Single Line Text Field
                            TextField("Enter text here", text: self.$textFieldString)
                                .padding(EdgeInsets(top: 0, leading: 24, bottom: 8, trailing: 48))
                        }
                    }
//                  Send message button
                    Button(action: {
                        if !(self.textFieldString.trimmingCharacters(in: .whitespaces).isEmpty) {
                            let message: String = self.textFieldString
                            self.sendUserMessage()
                            self.sendChatbotMessage(message: message)
                        }
                    }){
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 24))
                            .foregroundColor(convertHextoRGB(hexColor: greenColor))
                            .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.48), radius: 3, x: 3, y: 6)
                    }
                    .padding(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8))
                }
                .frame(width: geometry.size.width, height: 70, alignment: .bottom)
//              Navigation Bar
                NavigationBar()
                    .frame(width: geometry.size.width, height: 80)
            }.onAppear(perform: {
                // Only when the login did not give one
                if self.userInformation.id == "" {
                    self.userInformation.id = readUserID(moc: self.moc) ?? ""
                }
            })
        }
    }
}
