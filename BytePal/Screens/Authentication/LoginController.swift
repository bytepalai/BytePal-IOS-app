//
//  LoginController.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Login calls to the BytePal server (/login, /facebook, /google) and the logout of each account type.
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
    
    // Login with Facebook on /facebook. id is the Facebook user id, the access token is not sent to the server
    func facebookLogin (id: String, email: String, first_name: String, last_name: String) -> String {
    //      Init
            let semaphore = DispatchSemaphore (value: 0) //Create counter for async management
            var loginStatus: String = ""

    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/facebook")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"

    //      Define body POST Request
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

    //      Return loginStatus
            return loginStatus
    }
    
    // Login with Google on /google. id is the Google idToken that the server can check with Google.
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

    //      Return loginStatus
            return loginStatus
        }
}

// Finds which account type is logged in and logs it out
class SocialMediaAuth {
    
    // Facebook Single Sign On
    func fbSSO() -> String {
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
        }
        
        return userID
    }
    
    // Logging out of Facebook on this phone
    func fbLogout(){
        let fbLoginManager: LoginManager = LoginManager()
        fbLoginManager.logOut()
    }
    
    // Returns the type of the account logged in
    func accountLoggedIn() -> String {
        // currentUser is only set after a sign in during this run, it is not restored at launch
        if(GIDSignIn.sharedInstance()?.currentUser != nil){
            return "Google"
        } else if (AccessToken.current ?? nil) != nil {
            // The Facebook SDK keeps its token between launches, so check that it is still valid
            if !AccessToken.current!.isExpired {
                return "Facebook"
            }
        } else {
            return "Personal"
        }
        return ""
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
    @Published var signedIn: Bool = false
    @Published var userID: String = ""

    // Signin Handeler
    // Called by the Google SDK when the user finished signing in. Gets the user_id and keeps it for LoginView.swift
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
        // Token signed by Google, it proves who the user is
        let idToken: String = user.authentication.idToken
        // Force unwraps the profile, so an account without a family name crashes here
        let email: String = GIDSignIn.sharedInstance().currentUser!.profile.email
        let givenName: String = GIDSignIn.sharedInstance().currentUser!.profile.givenName
        let familyName: String = GIDSignIn.sharedInstance().currentUser!.profile.familyName
        
        // Runs on the main thread and blocks it until the server answers
        let userID: String = bytepalAuth.googleLogin(id: idToken, email: email, first_name: givenName, last_name: familyName)
        
        self.userID = userID
        self.signedIn = true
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
