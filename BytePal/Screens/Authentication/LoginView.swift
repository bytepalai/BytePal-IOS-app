//
//  LoginView.swift
//  SwiftUIChatMessage
//
//  Created by may on 6/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Login screen and first page of the app: email login, and the Facebook, Google and signup buttons.
// Shown by ContentView.swift, goes to ChatView or SignupView.
import Foundation
import SwiftUI
import CoreData
import FBSDKCoreKit
import FBSDKLoginKit
import GoogleSignIn

// Logo and BytePal name at the top of the login screen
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

// Look of the Login button. The action is in LoginView below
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

// Facebook button. Logs in on Facebook, gets the user_id from /facebook then opens the chat
struct FacebookLogin: View {
    // container is never set and never used
    var container: NSPersistentContainer!
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @State var isShowingChatView = false
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()

    // Opens the Facebook page then sends the Facebook id and email to the server
    func loginFB() {
        var id: String = ""
        var email: String = ""
        var firstName: String = ""
        var lastName: String = ""
        var userID: String = ""
        
        // Logging out first so the user can choose another Facebook account
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
        // Opening the Facebook page and asking only for the email permission
        fbLoginManager.logIn(permissions: ["email"], from: UIApplication.shared.windows.last?.rootViewController) { (result, error) -> Void in
            
            // Handeler FB Login
            
            // Set ID
            id = result!.token!.userID
            
            // Get user profile infromation
            let tokenString: String = result!.token!.tokenString    // Set FBGraphAPI token
            let request = FBSDKLoginKit.GraphRequest(               // Make FBGraphAPI request object
                graphPath: "me",
                parameters: ["fields": "email, name"],              // Specify data request from Facebook Graph API "User" Root Node
                tokenString: tokenString,
                version: nil,
                httpMethod: .get
            )
            request.start(completionHandler: {connection, result, error in  // Send FBGraphAPI Request
                
                // Handeler for request
                if let userProfile = result as? [String: String] {
                    // Set email
                    email = userProfile["email"]!
                    
                    // Set names
                    let fullName = userProfile["name"]
                    let names: [String] = fullName!.components(separatedBy: " ")
                    let namesNum: Int = names.count
                    switch namesNum {
                        case 2:
                            firstName = names[0]
                            lastName = names[1]
                        case 3:
                            firstName = names[0]
                            lastName = names[2]
                        default:
                            firstName = ""
                            lastName = ""
                            print("Error no name recieved")
                    }
                }
            })
            
            userID = BytePalAuth().facebookLogin(id: id, email: email, first_name: firstName, last_name: lastName)
            
            // Saved userID if it exists
            if userID != "" {
                let userInformation: User = User(context: self.moc)
                userInformation.id = userID
                try? self.moc.save()
                self.isShowingChatView = true
            }
        }
    }
    
    // Blue round button with the letter f. The NavigationLink is invisible and opens the chat when isShowingChatView is true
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
                NavigationLink(destination: ChatView().environmentObject(messages), isActive: self.$isShowingChatView){EmptyView()}
            }
        }
    }
}

// Google button. The sign in answer arrives in GoogleDelegate, then onAppear below copies it and opens the chat
struct GoogleLogin: View {
    var container: NSPersistentContainer!
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var googleDelegate: GoogleDelegate
    @State var isShowingChatView = false
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()
    
    // Both branches show the same button. Reading signedIn redraws the view after the sign in, which runs onAppear again
    var body: some View {
        VStack {
            Group {
                if googleDelegate.signedIn {
                    Button(action: {
                        GIDSignIn.sharedInstance().signIn()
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
                } else {
                    Button(action: {
                        GIDSignIn.sharedInstance().signIn()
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
                }
            // Runs when the button appears, before the sign in and again after it
            }.onAppear(perform: {
                if(GIDSignIn.sharedInstance()?.currentUser != nil){

                    // Saved userID if it exists
                    if self.googleDelegate.userID != "" {
                        let userInformation: User = User(context: self.moc)
                        userInformation.id = self.googleDelegate.userID
                        try? self.moc.save()
                        // Opening the chat
                        self.isShowingChatView = true
                    }
                    self.isShowingChatView = self.googleDelegate.signedIn
                }
            })
            NavigationLink(destination: ChatView().environmentObject(messages), isActive: self.$isShowingChatView){EmptyView()}
        }
    }
}

// Email and password fields with the Login button
struct PersonalLogin: View {
    var body: some View {
        NavigationLink(destination: SignupView()){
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

// "Register" line with the Facebook, Google and email buttons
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

// Login page with the Facebook, Google and email logins
struct LoginView: View {
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()
    var loginViewModel: LoginViewModel = LoginViewModel()
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreData: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    // Not used in the page
    @State var TextForMultiLine: String =
        """
        """
    @State var email: String = ""
    @State var password: String = ""
    @State var loginResp: String = ""
    @State var loginError: String = ""
    @State var isShowingChatView = false
    
    
    // Same request as personalLogin in LoginController.swift. The button below calls that one, so this function is not used
    func login (email: String, password: String) -> String {
        let semaphore = DispatchSemaphore (value: 0)
        var loginStatus: String = ""

        let parameters = "{  \n   \"email\":\"\(email)\",\n   \"password\":\"\(password)\"\n}"
        let postData = parameters.data(using: .utf8)

        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/login")!,timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        request.httpMethod = "POST"
        request.httpBody = postData

        // The server answers {"user_id": "..."} when the login is good
        struct responseStruct: Decodable {
            var user_id: String
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            // Without a network signal() is never called and the wait never ends
            guard let data = data else {
                print(String(describing: error))
                loginStatus = ""
                return
            }
            do {
                if String(data: data, encoding: .utf8)! == "Wrong Password" {
                    loginStatus = "Wrong email or password"
                } else {
                    // Set user_id
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let user_id: String = reponseObject.user_id
                    loginStatus = user_id
                }
            } catch {
                print(error)
            }
            semaphore.signal()
        }

        task.resume()
        semaphore.wait()
        
        return loginStatus
    }
    
    // Email login form, with the social buttons under it
    var body: some View {
        NavigationView {
            VStack {
                LargeLogo()
                // Red error text, only used for a wrong email or password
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
                    // Blocks the screen while /login is answering
                    let loginStatus: String = BytePalAuth().personalLogin(email: self.email, password: self.password)
                    if loginStatus == "Wrong email or password" {
                        self.loginError = "Wrong email or password"
                    }else {
                        self.userInformation.user_id = loginStatus
                        // Nothing was added to Core Data here, so an email user has to login again at the next launch
                        try? self.moc.save()
                        self.isShowingChatView = true
                    }
                }){
                    LoginButtonView()
                    
                }
                Divider()
                SignupBar()
                NavigationLink(destination: ChatView().environmentObject(messages).environmentObject(userInformation), isActive: self.$isShowingChatView){EmptyView()}
            }
        }
        .onAppear(perform: {
            // Load messages from cache
            var id: String = ""
            
            for item in self.MessagesCoreData {
                self.messages.list.insert(MessageView(id: item.id ?? UUID(), message: MessageInformation(content: item.content ?? "Unkown", isCurrentUser: item.isCurrentUser)), at: self.messages.list.startIndex)
            }
            
            // Check if Facebook Login already logged in
            if (AccessToken.current ?? nil) != nil {
                if !AccessToken.current!.isExpired {
                    for userInfo in self.UserInformationCoreData {
                        id = userInfo.id ?? ""
                    }
                    self.userInformation.user_id = id
                    self.isShowingChatView = true
                }
            }
            
        })
    }
}

// Preview for Xcode only
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
