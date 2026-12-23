//
//  LoginView.swift
//  SwiftUIChatMessage
//
//  Created by may on 6/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation
import SwiftUI
import CoreData
import FBSDKCoreKit
import FBSDKLoginKit
import GoogleSignIn

struct LargeLogo: View {
    var body: some View {
        VStack {
            Image("logo")
                .resizable()
                .frame(width: 160, height: 160)
                .fixedSize()
                .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.35), radius: 5, x: 5, y: 7)
            Text("BytePal")
//                        .padding(16)
                .font(.custom(fontStyle, size: 32))
                .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.24), radius: 3, x: 3, y: 6)
                .foregroundColor(Color(UIColor.white))
                .background(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(convertHextoRGB(hexColor: "1864C4"))
                        .frame(width: 290, height: 56)
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.48), radius: 6, x: 6, y: 8)
                )
                .padding(16)
        }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 24, trailing: 16))
    }
}

struct LoginButtonView: View {
    var body: some View {
        Text("Login")
            .padding(8)
            .font(.custom(fontStyle, size: 20))
            .foregroundColor(Color(UIColor.black))
            .cornerRadius(15)
            .shadow(color: convertHextoRGB(hexColor: "888888").opacity(0.64), radius: 3, x: 1, y: 3)
            .background(
                ZStack{
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(Color(UIColor.white))
                        .frame(width: 72, height: 30)
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.16), radius: 6, x: -2, y: -2)
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(Color(UIColor.white))
                        .frame(width: 72, height: 30)
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.48), radius: 6, x: 5, y: 5)
                }            )
        .padding(EdgeInsets(top: 0, leading: 0, bottom: 32, trailing: 0))
    }
}

// First and last word of the name. A name with one word has no last name
func splitFullName(fullName: String) -> [String] {
    let names: [String] = fullName.components(separatedBy: " ").filter { $0 != "" }
    return [names.first ?? "", names.count > 1 ? names[names.count - 1] : ""]
}

struct FacebookLogin: View {
    var container: NSPersistentContainer!
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    // Error displayed over the login page
    @State var facebookError: String = ""
    @State var isShowingFacebookError = false

    func loginFB() {
        var email: String = ""
        var firstName: String = ""
        var lastName: String = ""
        
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
        fbLoginManager.logIn(permissions: ["email"], from: UIApplication.shared.windows.last?.rootViewController) { (result, error) -> Void in
            
            // Handeler FB Login
            // result is nil when Facebook returns an error, for example without a network
            if let error = error {
                print(error.localizedDescription)
                self.facebookError = noAnswerMessage
                self.isShowingFacebookError = true
                return
            }
            // No token means that the user closed the Facebook page
            if let fbAccessToken = result?.token {
                let id: String = fbAccessToken.userID
                // Get user profile infromation
                let tokenString: String = fbAccessToken.tokenString    // Set FBGraphAPI token
                let request = FBSDKLoginKit.GraphRequest(               // Make FBGraphAPI request object
                    graphPath: "me",
                    parameters: ["fields": "email, name"],              // Specify data request from Facebook Graph API "User" Root Node
                    tokenString: tokenString,
                    version: nil,
                    httpMethod: .get
                )
                
                request.start(completion: {connection, result, error in  // Send FBGraphAPI Request
                    
                    // Handeler for request
                    if let userProfile = result as? [String: Any] {
                        // Set email
                        // The user can refuse to share it. Not sending an empty email, the account is created with it
                        email = userProfile["email"] as? String ?? ""
                        if email == "" {
                            self.facebookError = "Facebook did not share your email. Please register with your email instead"
                            self.isShowingFacebookError = true
                            return
                        }
                        // Set names
                        let names: [String] = splitFullName(fullName: userProfile["name"] as? String ?? "")
                        firstName = names[0]
                        lastName = names[1]
                        
                        BytePalAuth().facebookLogin(id: id, email: email, first_name: firstName, last_name: lastName) { userID in
                            if userID == "" {
                                self.facebookError = noAnswerMessage
                                self.isShowingFacebookError = true
                                return
                            }
                            BytePalAuth().createAgent(id: userID) { _ in
                                // Write user information to cache and RAM
                                saveUserInformation(id: userID, email: email, firstName: firstName, lastName: lastName, moc: self.moc, userInformation: self.userInformation, messages: self.messages)
                                self.userInformation.isShowingChatView = true
                            }
                        }
                    } else {
                        self.facebookError = noAnswerMessage
                        self.isShowingFacebookError = true
                    }
                })
            }
        }
    }
    
    var body: some View {
        Button(action: {
            self.loginFB()
        }){
            VStack {
                Text("f")
                    .font(.custom(fontStyle, size: 20))
                    .foregroundColor(Color(UIColor.white))
                    .background(
                        Circle()
                            .fill(convertHextoRGB(hexColor: "3B5998"))
                            .frame(width: 32, height: 32)
                            .shadow(color: Color(UIColor.black).opacity(0.48), radius: 4, x: 3, y: 3)
                    )
                    .padding(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 22))
            }
        }
            .alert(isPresented: self.$isShowingFacebookError) {
                Alert(title: Text(self.facebookError))
            }
    }
}

struct GoogleLogin: View {
    var container: NSPersistentContainer!
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    
    // Error displayed over the login page
    @State var googleError: String = ""
    @State var isShowingGoogleError = false
    
    func loginGoogle() {
        googleDelegate.signIn { error in
            if let error = error {
                self.googleError = error
                self.isShowingGoogleError = true
            } else if self.googleDelegate.userID != "" {
                // Write user information to cache and RAM
                saveUserInformation(id: self.googleDelegate.userID, email: self.googleDelegate.email, firstName: self.googleDelegate.firstName, lastName: self.googleDelegate.lastName, moc: self.moc, userInformation: self.userInformation, messages: self.messages)
                self.userInformation.isShowingChatView = true
            }
        }
    }
    
    var body: some View {
        Button(action: {
            self.loginGoogle()
        }){
            Text("G")
                .font(.custom(fontStyle, size: 24))
                .foregroundColor(Color(UIColor.white))
                .background(
                    Circle()
                        .fill(convertHextoRGB(hexColor: "DB3236"))
                        .frame(width: 32, height: 32)
                        .shadow(color: Color(UIColor.black).opacity(0.32), radius: 4, x: 3, y: 3)
                    )
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12))
        }
            .alert(isPresented: self.$isShowingGoogleError) {
                Alert(title: Text(self.googleError))
            }
    }
}

struct PersonalLogin: View {
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    
    var body: some View {
        NavigationLink(destination: SignupView().environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate)){
            Image(systemName: "envelope.fill")
                .font(.system(size: 16))
                .foregroundColor(Color(UIColor.white))
                .shadow(color: Color(UIColor.black).opacity(0.32), radius: 6, x: 3, y: 3)
                .background(
                    Circle()
                        .fill(convertHextoRGB(hexColor: "1757A8"))
                        .frame(width: 32, height: 32)
                        .shadow(color: Color(UIColor.black).opacity(0.32), radius: 4, x: 3, y: 3)
                    )
                .padding(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 12))
        }
    }
}

struct SignupBar: View {
    var body: some View {
        HStack {
            Text("Register")
                .font(.custom(fontStyle, size: 20))
                .padding(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 48))
            FacebookLogin()
            GoogleLogin()
            PersonalLogin()
        }
            .padding(EdgeInsets(top: 0, leading: 0, bottom: 240, trailing: 0))
    }
}

struct LoginView: View {
    var loginViewModel: LoginViewModel = LoginViewModel()
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: [NSSortDescriptor(key: "date", ascending: true)]) var MessagesCoreData: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    @State var TextForMultiLine: String =
        """
        """
    @State var email: String = ""
    @State var password: String = ""
    @State var loginResp: String = ""
    @State var loginError: String = ""
    // True during the call to the server, the button is off so the login is sent once
    @State var isLoggingIn: Bool = false
    
    func loadMessage(message: Message) {
        // Older versions saved an empty row when the server did not answer, it crashed the app here at each launch
        guard let id = message.id, let content = message.content else {
            return
        }
        self.messages.list.insert(["id": id, "content": content, "isCurrentUser": message.isCurrentUser], at: self.messages.list.startIndex)
    }
    
    var body: some View {
        NavigationView {
            VStack {
                LargeLogo()
                Text(loginError)
                    .foregroundColor(Color(UIColor.systemRed))
                    .font(.custom(fontStyle, size: 18))
                TextField("Enter email", text: $email)
                    .padding(EdgeInsets(top: 0, leading: 32, bottom: 16, trailing: 0))
                    .autocapitalization(.none)
                SecureField("Enter password", text: $password)
                    .padding(EdgeInsets(top: 0, leading: 32, bottom: 16, trailing: 0))
                    .autocapitalization(.none)
                Button(action: {
                    self.isLoggingIn = true
                    BytePalAuth().personalLogin(email: self.email, password: self.password) { loginStatus in
                        self.isLoggingIn = false
                        if loginStatus == wrongPasswordMessage {
                            self.loginError = wrongPasswordMessage
                        } else if loginStatus == "" {
                            self.loginError = noAnswerMessage
                        } else {
                            self.loginError = ""
                            saveUserInformation(id: loginStatus, email: self.email, firstName: "", lastName: "", moc: self.moc, userInformation: self.userInformation, messages: self.messages)
                            self.userInformation.isShowingChatView = true
                        }
                    }
                }){
                    LoginButtonView()
                }
                    .disabled(self.isLoggingIn)
                Divider()
                SignupBar()
                
            }.onAppear(perform: {
                // Load messages from cache
                var messageNumber: Int = 0
                // This page appears again when the user comes back from the signup, the messages are already loaded then
                if self.messages.list.isEmpty != true {
                    // Nothing to load
                }
                else if self.MessagesCoreData.isEmpty != true {
                    let messageCount: Int = self.MessagesCoreData.count
                    let lastMessageLowestIndex: Int = messageCount - 2
                    for message in self.MessagesCoreData {
                        if messageNumber >= lastMessageLowestIndex {
                            self.messages.lastMessages.append(message.content ?? "")
                        }
                        self.loadMessage(message: message)
                        messageNumber += 1
                    }
                }
                else {
                    self.messages.lastMessages.append(userNoMessages)
                    self.messages.lastMessages.append(chatbotNoMessages)
                }
                                
                // Opening the chat directly when a user is still logged in, by email, Google or Facebook
                if let id = readUserID(moc: self.moc) {
                    for userInfo in self.UserInformationCoreData {
                        self.userInformation.email = userInfo.email ?? ""
                        self.userInformation.firstName = userInfo.firstName ?? ""
                        self.userInformation.lastName = userInfo.lastName ?? ""
                        self.userInformation.fullName =  (userInfo.firstName ?? "") + " " + (userInfo.lastName ?? "")
                    }
                    self.userInformation.id = id
                    IAPManager.shared.userID = id
                    self.userInformation.isShowingChatView = true
                }
            })
        }
            .navigationBarBackButtonHidden(true)
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
