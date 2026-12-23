//
//  LoginController.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Login calls to the BytePal server (/login, /facebook, /google, /create_agent) and the logout of each account type.
// Used by LoginView.swift, AccountSettingsView.swift and AppDelegate.swift.
import Foundation
import SwiftUI
import FBSDKLoginKit
import GoogleSignIn

// Calls that exchange a login for the user_id of BytePal. The user_id is all the other calls need
class BytePalAuth {
    
    // Gives the user_id to the userID callback, or the error text to display. Not called, LoginView.swift has its own copy
    static func login (email: String, password: String, userID: @escaping (String) -> Void) {
//      Init
        let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
        // Stays "" when the answer cannot be read, LoginView.swift does not treat this as an error
        var loginStatus: String = ""

//      Define header of POST Request
        // timeoutInterval infinity means the request itself never gives up
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/login")!,timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
//      Define body POST Request
        // Writing the JSON by hand. A quote or a backslash in the password breaks the JSON
        let parameters = "{  \n   \"email\":\"\(email)\",\n   \"password\":\"\(password)\"\n}"
        let postData = parameters.data(using: .utf8)
        request.httpBody = postData
        
        // Define JSON response format
        // The server answers {"user_id": "..."} when the login is good
        struct responseStruct: Decodable {
            var user_id: String
        }
        
//      Create Post Request
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
//          Handle Response
            // No network or no answer. semaphore.signal() is not called here, so the wait below never ends and the app freezes
            guard let data = data else {
                print(String(describing: error))
                loginStatus = ""
                return
            }
            do {
                // The server sends this plain text instead of JSON when the email or the password is wrong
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
        // Sending the request, then blocking until signal() is called above
        task.resume()
        semaphore.wait()
        
//      Return loginStatus
        userID(loginStatus)
    }
    
    // id is the Facebook user id. Returns the email, the names and the user_id under "id" ("" when it failed)
    static func facebookLogin (id: String, email: String, givenName: String, familyName: String) -> [String: String] {
        
            // Init
            let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
            var loginStatus: String = ""
            var userInformation: [String: String] = [String: String]()
        
            // Set email and name
            userInformation["email"] = email
            userInformation["givenName"] = givenName
            userInformation["familyName"] = familyName

            // Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/facebook")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

            // Define body POST Request
            // Same JSON written by hand, a quote in the name breaks it
            let parameters = """
            {
                \"id\": \"\(id)\",
                \"email\": \"\(email)\",
                \"givenName\": \"\(givenName)\",
                \"familyName\": \"\(familyName)\"
            }
            """

            let postData = parameters.data(using: .utf8)
            request.httpBody = postData

            // Define JSON response format
            struct responseStruct: Decodable {
                var user_id: String
            }

            // Create Post Request
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                // Handle Response
                // Same problem as /login, the wait below never ends without a network
                guard let data = data else {
                    print(String(describing: error))
                    loginStatus = ""
                    return
                }
                do {
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let user_id: String = reponseObject.user_id
                    loginStatus = user_id
                } catch {
                    print(error)
                }
                semaphore.signal()
            }
            // Sending the request and blocking until the answer
            task.resume()
            semaphore.wait()
        
            // Set BytePal User ID
            userInformation["id"] = loginStatus
        
            // Return loginStatus
            return userInformation
    }
    
    // id goes in the idToken field of /google. Returns the user_id, "" when it failed
    static func googleLogin (id: String, email: String, givenName: String, familyName: String) -> String {
    //      Init
            let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
            var loginStatus: String = ""

    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/google")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

    //      Define body POST Request
        
            let parameters = """
            {
                \"idToken\": \"\(id)\",
                \"email\": \"\(email)\",
                \"givenName\": \"\(givenName)\",
                \"familyName\": \"\(familyName)\"
            }
            """
            
            let postData = parameters.data(using: .utf8)
            request.httpBody = postData

            // Define JSON response format
            struct responseStruct: Decodable {
                var user_id: String
            }
        
    //      Create Post Request
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
    //          Handle Response
                // Same problem as /login, the wait below never ends without a network
                guard let data = data else {
                    print(String(describing: error))
                    loginStatus = ""
                    return
                }
                do {
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let user_id: String = reponseObject.user_id
                    loginStatus = user_id
                } catch {
                    print(error)
                }
                semaphore.signal()
            }
        
            // Sending the request and blocking until the answer
            task.resume()
            semaphore.wait()

            // Pass loginStatus to handler
            return loginStatus
        }
}

// Finds which account type is logged in and logs it out. Used by LoginView.swift and AccountSettingsView.swift
class SocialMediaAuth {
    // Logging out of Facebook on this phone, clears the saved access token
    func fbLogout() {
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
    }
    
    // Logging out of Google on this phone
    func GoogleLogout() {
        print("--------- sign out Google")
        GIDSignIn.sharedInstance()?.signOut()
    }
    
    // Nothing to do for the email login, there is no token to clear
    func personalLogout() {
        print("------ Personal Logout")
    }
    
    // Logs out the account type found by getAccountLoginStatus. personalLoginStatus is userInformation.isLoggedIn
    func logout(personalLoginStatus: Bool) {
        let account: String = self.getAccountLoginStatus(personalLoginStatus: personalLoginStatus)
        switch account {
            case "Facebook":
                print("----- Logged out of Facebook")
                self.fbLogout()
            case "Google":
                print("----- Logged out of Google")
                self.GoogleLogout()
            case "Personal":
                print("----- Logged out of Personal")
                self.personalLogout()
            default:
                print("----- Error: Account did not logout succesfully")
        }
    }
    
    // Returns "Google", "Facebook", "Personal" or "logged out". Google is checked first.
    // With an expired Facebook token it returns "logged out", even when the email account is logged in
    func getAccountLoginStatus(personalLoginStatus: Bool) -> String {
        
        if(GIDSignIn.sharedInstance()?.currentUser != nil){
            print("---- Google")
            return "Google"
        } else if (AccessToken.current ?? nil) != nil {
            if !AccessToken.current!.isExpired {
                print("---- Facebook")
                return "Facebook"
            }
        } else if personalLoginStatus {
            print("---- Personal")
            return "Personal"
        } else {
            print("---- Logged Out")
            return "logged out"
        }
        print("---- Error 2")
        return "logged out"
    }
}

// Holds the navigation state of the Facebook login, not used by the current LoginView.swift
class FBLogin: ObservableObject {
    @Published var isShowingChatView: Bool = false
}

// Receives the answer of Google sign in, set as the delegate in AppDelegate.swift.
// LoginView.swift reads userID, email and the names from here when it appears again
class GoogleDelegate: NSObject, GIDSignInDelegate, ObservableObject {
    let bytepalAuth: BytePalAuth = BytePalAuth()
    // user_id given by the BytePal server, "" as long as nobody signed in with Google
    @Published var userID: String = ""
    @Published var email: String = ""
    @Published var givenName: String = ""
    @Published var familyName: String = ""
    @Published var signedIn: Bool = false

    // Signin Handeler
    // Called by the Google SDK when the user finished signing in. Gets the user_id and keeps it for GoogleLoginButton.swift
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!)  {
        // Also comes here when the user closes the Google page without signing in
        if let error = error {
            if (error as NSError).code == GIDSignInErrorCode.hasNoAuthInKeychain.rawValue {
                print("The user has not signed in before or they have since signed out.")
            } else {
                print("\(error.localizedDescription)")
            }
            return
        }
        
        let clientID: String =  user.authentication.clientID
        // Force unwraps the profile, so an account without a family name crashes here
        let email: String = GIDSignIn.sharedInstance().currentUser!.profile.email
        let givenName: String = GIDSignIn.sharedInstance().currentUser!.profile.givenName
        let familyName: String = GIDSignIn.sharedInstance().currentUser!.profile.familyName
        
        let userID: String = BytePalAuth.googleLogin(
                                id: clientID,
                                email: email,
                                givenName: givenName,
                                familyName: familyName
                            )
        
        // Always true, so an empty userID from a failed call is accepted too
        if clientID != "" {
            // Save user metadata
            self.userID = userID
            self.email = email
            self.givenName = givenName
            self.familyName = familyName
            self.signedIn = true
        }
    }
    
    //Create Agent Handeler
    func createAgent(id: String) {
        
        //  Indicates status if the chatbot user agent is created or not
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
        
        // Not used, the answer is read as plain text
        struct createAgentStruct: Decodable {
            var user_id: String
        }
        
        //      promise handler (completion handler in Apple Dev Doc)
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            // No answer: signal() is missing so the wait below never ends
            guard let data = data else {
                print(String(describing: error))
                return
            }
            do {
                // Parse response
                let dataResponse: String = String(data: data, encoding: .utf8)!

                // The server answers this exact text for a new agent, any other text means it already exists
                if dataResponse != "New Agent created" {
                    err = 1
                }
            }
            semaphore.signal()
        }
        
        // Sending the request and blocking until the answer
        task.resume()
        semaphore.wait()

        if err == 0 {
            self.signedIn = true
        } else {
            print("------- Agent ALREADY created")
        }
    }
    
    // Signout Handeler
    // Called when the user disconnects the Google account from the app
    func sign(_ signIn: GIDSignIn!, didDisconnectWith user: GIDGoogleUser!, withError error: Error!) {
        if let error = error {
            if (error as NSError).code == GIDSignInErrorCode.hasNoAuthInKeychain.rawValue {
                print("The user has not signed in before or they have since signed out.")
            } else {
                print("\(error.localizedDescription)")
            }
            return
        }
        // Only this flag changes, the userID stays in memory
        self.signedIn = false
    }
}
