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
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    @State var isShowingChatView = false

    // Runs the whole Facebook login: Facebook page, profile request, /facebook, /create_agent, then save and navigate
    func loginFB() {
        var email: String = ""
        var firstName: String = ""
        var lastName: String = ""
        var fbUserInformation: [String: String] = [String: String]()
        
        // Logging out first so the user can choose another Facebook account
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
        // Opening the Facebook page and asking only for the email permission
        fbLoginManager.logIn(permissions: ["email"], from: UIApplication.shared.windows.last?.rootViewController) { (result, error) -> Void in
            
            // Handeler FB Login
            // result is nil when Facebook returns an error (no network for example), so this force unwrap crashes
            if let fbAccessToken = result!.token {
                // Facebook user id, sent to the BytePal server as the proof of who the user is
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
                
                // Asking Facebook for the email and the name of the user
                request.start(completionHandler: {connection, result, error in  // Send FBGraphAPI Request
                    
                    // Handeler for request
                    // Only works when every value in the answer is a string
                    if let userProfile = result as? [String: String] {
                        // Set email
                        // Crashes when the Facebook account has no email or the user refused to share it
                        email = userProfile["email"]!
                        // Set names
                        // Splitting the full name, the middle name is dropped when there are three words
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
                            // One word or more than three words: the first and last name stay empty
                            default:
                                firstName = ""
                                lastName = ""
                                print("Error no name recieved")
                        }
                        
                        // Blocks the main thread until the server answers
                        fbUserInformation = BytePalAuth().facebookLogin(id: id, email: email, first_name: firstName, last_name: lastName)

                        // Saved userID if it exists
                        // "" means that the server did not give a user_id, nothing is shown to the user in this case
                        if fbUserInformation["id"]! != "" {
                            
                            // Create Agent
                            self.createAgent(id: fbUserInformation["id"]!)
                            
                            // Write user information to cache
                            // Adding a new User row in Core Data. The old rows are not removed
                            let userInformationCoreDataWrite: User = User(context: self.moc)
                            userInformationCoreDataWrite.id = fbUserInformation["id"]!
                            userInformationCoreDataWrite.email = fbUserInformation["email"]!
                            userInformationCoreDataWrite.firstName = fbUserInformation["firstName"]!
                            userInformationCoreDataWrite.lastName = fbUserInformation["lastName"]!
                            try? self.moc.save()
                            
                            print("---- FB (user ID): \(fbUserInformation["id"]!)")
                            
                            // Same values in RAM so the other screens can use them now
                            // Write user information to RAM
                            self.userInformation.id = fbUserInformation["id"]!
                            print("---- FB (userInformation 1): \(self.userInformation.id)")
                            self.userInformation.email = fbUserInformation["email"]!
                            self.userInformation.firstName = fbUserInformation["firstName"]!
                            self.userInformation.lastName = fbUserInformation["lastName"]!
                            self.userInformation.fullName = fbUserInformation["firstName"]! + " " + fbUserInformation["lastName"]!
                            
                            // Opening the chat
                            self.isShowingChatView = true
                        }
                    }
                })
            }
        }
    }
    
    // Creating the chatbot agent of this user_id on /create_agent, same code as in LoginController.swift
    func createAgent(id: String) {
        var err: Int = 0
        let semaphore = DispatchSemaphore (value: 0)
        let createAgentParameter = """
        {
            \"user_id\" : "\(id)"
        }
        """

        let postData = createAgentParameter.data(using: .utf8)
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/create_agent")!,timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = postData
        
        struct createAgentStruct: Decodable {
            var user_id: String
        }
        
        //      promise handler (completion handler in Apple Dev Doc)
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            // No network: signal() is not called so the app stays blocked on wait below
            guard let data = data else {
                print(String(describing: error))
                return
            }
            do {
                // Parse response
                let dataResponse: String = String(data: data, encoding: .utf8)!

                // Anything else than this text means the agent already exists
                if dataResponse != "New Agent created" {
                    err = 1
                }
            }
            semaphore.signal()
        }
        
        task.resume()
        semaphore.wait()

        // The chat is opened by loginFB in both cases
        if err == 0 {
            print("------- Agent created")
            self.isShowingChatView = true
        } else {
            print("------- Agent ALREADY created")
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
                NavigationLink(destination: ChatView().environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate), isActive: self.$isShowingChatView){EmptyView()}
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
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    @State var isShowingChatView = false
    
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
                    // Set by GoogleDelegate after /google answered
                    if self.googleDelegate.userID != "" {
                        
                        // Write user information to cache
                        // Adding a new User row in Core Data, the old rows are not removed
                        let userInformationCoreDataWrite: User = User(context: self.moc)
                        userInformationCoreDataWrite.id = self.googleDelegate.userID
                        userInformationCoreDataWrite.email = self.googleDelegate.email
                        userInformationCoreDataWrite.firstName = self.googleDelegate.firstName
                        userInformationCoreDataWrite.lastName = self.googleDelegate.lastName
                        try? self.moc.save()
                        
                        // Same values in RAM for the other screens
                        // Write user information to RAM
                        self.userInformation.id = self.googleDelegate.userID
                        self.userInformation.email = self.googleDelegate.email
                        self.userInformation.firstName = self.googleDelegate.firstName
                        self.userInformation.lastName = self.googleDelegate.lastName
                        self.userInformation.fullName = self.googleDelegate.firstName + " " + self.googleDelegate.lastName
                        
                        // Opening the chat
                        self.isShowingChatView = true
                    }
                }
            })
            NavigationLink(destination: ChatView().environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate), isActive: self.$isShowingChatView){EmptyView()}
        }
    }
}

// Envelope button that opens the signup page with email and password
struct PersonalLogin: View {
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
    
    // Passing the shared objects again because the new page is pushed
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

// Login page. Loads the saved messages, and goes straight to the chat when a Facebook or Google session exists
struct LoginView: View {
    var loginViewModel: LoginViewModel = LoginViewModel()
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreData: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreData: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var googleDelegate: GoogleDelegate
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
    
    // Adding one saved message at the start of the list, because the chat is drawn from the newest to the oldest.
    // Crashes when the saved message has no id or no content
    func loadMessage(message: Message) {
        self.messages.list.insert(["id": message.id!, "content": message.content!, "isCurrentUser": message.isCurrentUser], at: self.messages.list.startIndex)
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
                        // Any other result is taken as a user_id. When the login failed for another reason it is ""
                        // and the chat still opens with an empty user_id
                        self.userInformation.id = loginStatus
                        self.userInformation.email = self.email
                        // Nothing was added to Core Data here, so an email user has to login again at the next launch
                        try? self.moc.save()
                        self.isShowingChatView = true
                    }
                }){
                    LoginButtonView()
                }
                Divider()
                SignupBar()
                NavigationLink(destination: ChatView().environment(\.managedObjectContext, moc) .environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate), isActive: self.$isShowingChatView){EmptyView()}
                
            // Runs each time the login page appears, also after coming back to it
            }.onAppear(perform: {
                // Load messages from cache
                var messageNumber: Int = 0
                // Core Data returns the messages without a sort, so the order is not guaranteed
                if self.MessagesCoreData.isEmpty != true {
                    let messageCount: Int = self.MessagesCoreData.count
                    // The last two messages are the ones shown on the home screen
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
                                
                // Load user information
                // Only true for Facebook here, Google is not restored at launch
                if self.socialMediaAuth.getAccountLoggedIn() != "logged out" {
                    // Load user information from cache to RAM
                    // When there are several User rows the last one read wins
                    for userInfo in self.UserInformationCoreData {
                        self.userInformation.id = userInfo.id ?? ""
                        self.userInformation.email = userInfo.email ?? ""
                        self.userInformation.firstName = userInfo.firstName ?? ""
                        self.userInformation.lastName = userInfo.lastName ?? ""
                        self.userInformation.fullName =  (userInfo.firstName ?? "") + " " + (userInfo.lastName ?? "")
                    }
                    self.isShowingChatView = true
                }
            })
        }
            .navigationBarBackButtonHidden(true)
    }
}

// Preview for Xcode only
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
