//
//  MessageHistory.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Main part of the chat: list of messages, text field, send button and navigation bar.
// Sends the text to /interact with MakeRequest, plays the voice and saves both messages in Core Data.
import Foundation
import SwiftUI
import Speech
import Combine
import CoreData
import GoogleSignIn
import FBSDKLoginKit

// Chat history in RAM. Shared object created in SceneDelegate.swift
class Messages: ObservableObject {
    // Each message is a dictionary with id (UUID), content (String) and isCurrentUser (Bool). Index 0 is the newest one
    @Published var list: [[String: Any]] = [[String: Any]]()
    // Not updated anywhere, always -1
    @Published var messagesLeft: Int = -1
    // Last two messages, filled by LoginView.swift
    @Published var lastMessages: [String] = [String]()
}

// Chat view placed in ChatView.swift
struct MessageHistory: View{
    // container is never set and never used
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreData: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    // Gives the height of the keyboard so the text field can move up
    @ObservedObject private var keyboard = KeyboardResponder()
    // textFieldString is what the user is typing, messageString is the copy sent to the server
    @State public var textFieldString: String = ""
    @State public var messageString: String = ""
    // Not used
    @State var TextForMultiLine: String =
        """
        """
    @State var keyboardIsUp: Bool = false
    
    // Removing the lines between the messages. This changes every UITableView of the app
    init() {
        UITableView.appearance().tableFooterView = UIView()
        UITableView.appearance().separatorStyle = .none
    }
    
    // Saving the message of the user in Core Data, adding it to the list and clearing the text field.
    // Called from a background thread, although moc and the @State values belong to the main thread
    func sendUserMessage() {
//      Save user message to cache
        let messageListCoreData = Message(context: self.moc)
        messageListCoreData.id = UUID()
        messageListCoreData.content = self.textFieldString
        messageListCoreData.isCurrentUser = true
        try? self.moc.save()
        
//      Update message history with user message
        // This runs later on the main thread. textFieldString can already be cleared below, then the bubble is empty
        DispatchQueue.main.async {
            self.messages.list.insert(["id": UUID(), "content": self.textFieldString, "isCurrentUser": true], at: self.messages.list.startIndex)
        }
        
//      Clear message box
        // Keeping a copy for sendChatbotMessage
        self.messageString = self.textFieldString
        print(self.messageString)
        self.textFieldString = ""
    }
    
    // Sending the text to the server, then adding the answer to the list and to Core Data
    func sendChatbotMessage(){
        // This row is created before the answer. When the call fails it stays empty (no id, no content)
        // and it is saved with the next message, then LoginView.loadMessage crashes on it at the next launch
        let messageListCoreData = Message(context: self.moc)
        var message: String = ""
        
        DispatchQueue.global(qos: .userInitiated).async {
            // response1 is the text of BytePal, response2 the path of the voice file. Nothing comes back when the call fails
            MakeRequest.sendMessage(message: self.messageString, userID: self.userInformation.id){
                response1, response2 in
                message = response1
                // Playing the voice of the answer
                Sounds.playSounds(soundfile: response2)
               
                //Save bot message to cache
                messageListCoreData.id = UUID()
                messageListCoreData.content = message
                messageListCoreData.isCurrentUser = false
                try? self.moc.save()
                
                // Newest message first
                self.messages.list.insert(["id": UUID(), "content": message, "isCurrentUser": false], at: self.messages.list.startIndex)
            }
            
        }
        
    }
    
    
    // Messages on top, then the text field and the send button, then the navigation bar
    var body: some View {
        GeometryReader { geometry in
            VStack{
                
//              Render message history from bottom to top
                List {
                    // The list and each message are both turned by 180 degrees, so index 0 is displayed at the bottom
                    ForEach((0 ..< self.messages.list.count), id: \.self) { i in
                        MessageView(id: self.messages.list[i]["id"] as! UUID, message: MessageInformation(content: self.messages.list[i]["content"] as! String, isCurrentUser: self.messages.list[i]["isCurrentUser"] as! Bool))
                            .rotationEffect(.radians(.pi))
                    }
                }
                    .rotationEffect(.radians(.pi))
                    // 510 points high on every phone
                    .frame(width: geometry.size.width, height: 510, alignment: .bottom)
                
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
                        // Not sending when there are only spaces
                        if !(self.textFieldString.trimmingCharacters(in: .whitespaces).isEmpty) {
                            DispatchQueue.global(qos: .userInitiated).async {   // executing functions in here sends user message first
                                self.sendUserMessage()
                                self.sendChatbotMessage()
                            }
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
                // Moving the text field above the keyboard
                .padding(EdgeInsets(top: 0, leading: 0, bottom: self.keyboard.currentHeight, trailing: 0))
//              Navigation Bar
                NavigationBar()
                    .frame(width: geometry.size.width, height: 80)
            }.onAppear(perform: {
                // Load User ID from Cache to RAM
                // Using the user_id saved in Core Data. This replaces the one of the login that was just done,
                // so an old User row makes the messages go to the wrong account
                for userInfo in self.UserInformationCoreData {
                    self.userInformation.id = userInfo.id!
                }
            })
        }
    }
}
