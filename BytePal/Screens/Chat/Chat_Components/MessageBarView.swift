//
//  MessageBarView.swift
//  BytePal
//
//  Created by may on 11/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Text field and send button of the chat. Used by MessageHistory.swift.
// Sends the text to /interact with MakeRequest, plays the voice and saves both messages in Core Data.
import SwiftUI
import CoreData

// width and height are the size of the screen in points
struct MessageBarView: View {
    var width: CGFloat?
    var height: CGFloat?
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @ObservedObject var keyboard = KeyboardResponder()
    @State public var textFieldString: String = ""
    @State public var messageString: String = ""
    
    var body: some View {
        
        DividerCustom(color: Color(UIColor.systemGray3), length: Float(width ?? CGFloat(100)), width: 1)
            .shadow(color: Color(UIColor.systemGray4), radius: 1, x: 0, y: -1)
        
        // Message bar
        HStack {
            // Text field
            ZStack{
                RoundedRectangle(cornerRadius: 25, style: .continuous)                           // Text box border
                    .fill(Color(UIColor.white))
                    .frame(width: (width ?? CGFloat(66)) - 66 , height: 40)
                    .padding(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 0))
                    .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.33), radius: 4, x: 3, y: 3)
                // Text box entry area
                // Single Line Text Field
                TextField("Enter text here", text: self.$textFieldString)
                    .padding(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 48))
            }
                .padding([.top], 16)
            
            // Send button
            Button(action: {
                // Not sending a text made only of spaces
                if !(self.textFieldString.trimmingCharacters(in: .whitespaces).isEmpty) {
                    
                    // Send message
                    // In the background because the call to the server blocks the thread
                    DispatchQueue.global(qos: .userInitiated).async {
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
                .padding(EdgeInsets(top: 16, leading: 4, bottom: 0, trailing: 16))
            
        }
            .frame(
                width: width,
                height: (height ?? CGFloat(200))*0.02,
                alignment: .top
            )
            .padding([.bottom], keyboard.isUp ? 0 : (height ?? CGFloat(200))*0.06)
        
    }
    
    // Saving the text of the user in Core Data and adding it to the list on the screen
    func sendUserMessage() {
        // Save user information and message to cache
        let messageListCoreData = Message(context: self.moc)
        messageListCoreData.id = UUID()
        messageListCoreData.isCurrentUser = true
        messageListCoreData.content = self.textFieldString
        try? self.moc.save()
        
        if textFieldString != "" {
            // Update message history with user message
            DispatchQueue.main.async {
                print("----- string: \(self.textFieldString)")
                if self.messages.list.count > 0 {
                    print("----- mesage: \(self.messages.list[0])")
                }
                
                // Newest message first
                self.messages.list.insert(["id": UUID(), "content": self.textFieldString, "isCurrentUser": true], at: self.messages.list.startIndex)
                print("----- string: \(self.textFieldString)")
                if self.messages.list.count > 0 {
                    print("----- mesage: \(self.messages.list[0])")
                }
                self.textFieldString = ""
            }
        } else {
            print("Error: User message is blank")
        }

        // Clear message box
        // The text field may already be cleared by the block above, then an empty message is sent
        self.messageString = self.textFieldString
        
    }
    
    // Sending the text to the server, then adding the answer to the list and to Core Data
    func sendChatbotMessage(){
        // This row is created before the answer. When the call fails it stays empty (no id, no content)
        // and it is saved with the next message
        let messageListCoreData = Message(context: self.moc)
        var message: String = ""
        
        // response1 is the text of BytePal, response2 the path of the wav file
        MakeRequest.sendMessage(message: self.messageString, userID: self.userInformation.id){
            response1, response2 in
            
            message = response1
            // Playing the voice of BytePal
            Sounds.playSounds(soundfile: response2)
            
            //Save bot message to cache
            messageListCoreData.id = UUID()
            messageListCoreData.content = message
            messageListCoreData.isCurrentUser = false
            try? self.moc.save()
            
            DispatchQueue.main.async {
                self.messages.list.insert(["id": UUID(), "content": message, "isCurrentUser": false], at: self.messages.list.startIndex)
            }
        }
    }
}
