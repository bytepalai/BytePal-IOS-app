//
//  LoginController.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Login calls to the BytePal server (/login, /facebook, /google, /create_agent) and the logout of each account type.
// Used by LoginView.swift, AccountSettingsView.swift and AppDelegate.swift.
import Foundation
import SwiftUI
import FBSDKLoginKit
import GoogleSignIn

// Calls the login endpoints. Each function returns the user_id given by the server, or "" when the call failed.
// The calls wait with a semaphore, so the thread that calls them (the main one for a button) is blocked
class BytePalAuth {
    // Login with email and password on /login. Returns the user_id, or the text "Wrong email or password"
    func personalLogin (email: String, password: String) -> String {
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
        return loginStatus
    }
    
    // Login with Facebook on /facebook. id is the Facebook user id, the access token is not sent to the server.
    // Returns a dictionary with id (the BytePal user_id, "" when it failed), email, firstName and lastName
    func facebookLogin (id: String, email: String, first_name: String, last_name: String) -> [String: String] {
        
            // Init
            let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
            var loginStatus: String = ""
            var userInformation: [String: String] = [String: String]()
        
            // Set email and name
            userInformation["email"] = email
            userInformation["firstName"] = first_name
            userInformation["lastName"] = last_name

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
                \"first_name\": \"\(first_name)\",
                \"last_name\": \"\(last_name)\"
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
    
    // Login with Google on /google. id should be the Google idToken but GoogleDelegate gives the client id of the app, which proves nothing.
    // Returns the user_id, or "" when it failed
    func googleLogin (id: String, email: String, first_name: String, last_name: String) -> String {
    //      Init
            let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
            var loginStatus: String = ""

    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/google")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

    //      Define body POST Request
        
            // The server wants givenName and familyName here, not first_name and last_name like /facebook
            let parameters = """
            {
                \"idToken\": \"\(id)\",
                \"email\": \"\(email)\",
                \"givenName\": \"\(first_name)\",
                \"familyName\": \"\(last_name)\"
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
        
        // currentUser is only set after a sign in during this run, it is not restored at launch
        if(GIDSignIn.sharedInstance()?.currentUser != nil){
            return "Google"
        } else if (AccessToken.current ?? nil) != nil {
            // The Facebook SDK keeps its token between launches, so check that it is still valid
            if !AccessToken.current!.isExpired {
                return "Facebook"
            }
        } else if personalLoginStatus {
            return "Personal"
        } else {
            return "logged out"
        }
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
    @Published var firstName: String = ""
    @Published var lastName: String = ""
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
        
        print("------- Google: \(clientID)")
        
        let userID: String = bytepalAuth.googleLogin(
                                id: clientID,
                                email: email,
                                first_name: givenName,
                                last_name: familyName
                            )

        // Always true, so an empty userID from a failed call is accepted too
        if clientID != "" {
            // Save user metadata
            self.userID = userID
            self.email = email
            self.firstName = givenName
            self.lastName = familyName
            self.signedIn = true
        }
    }
    
    //Create Agent Handeler
    // Creating the chatbot agent of this user_id on /create_agent. Same code in LoginView.swift and SignupView.swift
    func createAgent(id: String) {
        // 0 when the agent was created, 1 when the server answered something else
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
