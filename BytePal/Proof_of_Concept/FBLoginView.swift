//
//  FBLogin.swift
//  BytePal
//
//  Created by may on 8/18/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test page for the first version of the Facebook login. Not in the Xcode target.
import SwiftUI
import FBSDKLoginKit

// Page with a Facebook login button and a Logout button
struct FBLoginView: View {
    @EnvironmentObject var userInfo: UserInformation
    @State private var isShowingChatView = false
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()

    // Logs in on Facebook then asks the BytePal server for the user_id
    func loginFB() {
        var id: String = ""
        var email: String = ""
        var firstName: String = ""
        var lastName: String = ""
        var userID: String = ""
        
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
        fbLoginManager.logIn(permissions: ["email"], from: UIApplication.shared.windows.last?.rootViewController) { (result, error) -> Void in
            
            // Handeler FB Login
            
            // Set ID
            // Crashes when the user cancels or when there is an error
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
            // Asking Facebook for the email and the name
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
            
            // Runs before the answer of Facebook, so the email and the names are always empty here
            userID = BytePalAuth().facebookLogin(id: id, email: email, first_name: firstName, last_name: lastName)
            
            if userID != "" {
                self.userInfo.user_id = userID
                self.isShowingChatView = true
            }
        }
    }
    
    // Logging out of Facebook on this phone
    func logoutFB() {
        socialMediaAuth.fbLogout()
    }

    
    var body: some View {
        VStack {
            NavigationLink(destination: ChatView(), isActive: self.$isShowingChatView){EmptyView()}

            Text("Login with").font(.footnote)

            HStack {
                Button(action: {
                    self.loginFB()
                }){
                    FacebookLogin()
                }
                    .padding(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    
                    .cornerRadius(8.0)
                Button(action: {
                    self.logoutFB()
                }){
                    Text("Logout")
                }
            }.padding()
        }
            .padding(.all, 32)
            // Going to the chat when a Facebook session already exists
            .onAppear(perform: {
                if let token = AccessToken.current,
                    !token.isExpired {
                    self.isShowingChatView = true
                }
            })
    }
}


// Preview for Xcode only
struct FBLoginView_Previews: PreviewProvider {
    static var previews: some View {
        FBLoginView()
    }
}
