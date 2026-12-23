//
//  PersonalLoginView.swift
//  BytePal
//
//  Created by Scott Hom on 6/30/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// First version of the login page with email and password, replaced by LoginView.swift. Not used.
import SwiftUI

// Logo and name of the app
struct title: View {
    var body: some View {
        VStack {
            Image("logo")
                .resizable()
                .frame(width: 160, height: 160)
                .fixedSize()
            Text("BytePal")
                .font(.custom(fontStyle, size: 32))
        }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 32, trailing: 16))
    }
}

// Login form
struct login: View {
    @State var email: String = ""
    @State var password: String = ""
    @State var erorrLogin: String = ""
    
    // Creating the agent of this user_id. Returns 0 when it was created, 1 for another answer
    func createAgent(id: String) -> Int{
            var err: Int = 0
            let semaphore = DispatchSemaphore (value: 0)
            
            // The comma after the last value makes this JSON invalid
            let createAgentParameter = """
            {
                \"user_id\" : "\(id)",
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
                // No network: signal() is missing so the wait never ends
                guard let data = data else {
                    print(String(describing: error))
                    return
                }
                do {
    //              Parse response
                    let dataResponse: String = String(data: data, encoding: .utf8)!
                    if dataResponse != "New Agent created" {
                        err = 1
                    }
                }
                semaphore.signal()
            }
            task.resume()
            semaphore.wait()
            return err
    }
        
    // Login on /login, returns the user_id
    func login(email: String, password: String) -> String {
        var userID: String?
        let semaphore = DispatchSemaphore (value: 0)
        
        // The comma after the last value makes this JSON invalid here too
        let loginParameters = """
        {
            \"email\" : \"\(email)\",
            \"password\" : "\(password)\",
        }
        """
        
        let postData = loginParameters.data(using: .utf8)
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/login")!,timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = postData
        
        // Answer of the login: {"user_id": "..."}
        struct userIDStruct: Decodable {
            var user_id: String
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else {
                print(String(describing: error))
                return
            }
            do {
                let reponseObject = try JSONDecoder().decode(userIDStruct.self, from: data)
                let responseData: String = reponseObject.user_id
                userID = responseData
            } catch {
                print(error)
            }
            semaphore.signal()
        }
        task.resume()
        semaphore.wait()
        // Crashes when the password is wrong, because the answer is a text and not JSON
        return userID!
    }

    // Email and password fields with the Login button
    var body: some View {
        GeometryReader {geometry in
            VStack (alignment: .center) {
                TextField("email", text: self.$email)
                    // 375 is the width in points of the phone used for the design
                    .frame(width: 375/2, height: 16)
                    .padding(8)
                // The password is visible while typing
                TextField("password", text: self.$password)
                    .frame(width: 375/2, height: 16)
                    .padding(8)
                Button(action: {
                    let id: String = self.login(email: self.email, password: self.password)
                    // This error is also shown when the agent already exists
                    if self.createAgent(id: id) == 1 {
                        self.erorrLogin = "Username or password incorrect"
                    }
                    else {
                        
                    }
                }) {
                    Text("Login").font(.custom(fontStyle, size: 20))
                }
                    .padding(8)
                Text("\(self.erorrLogin)")
                    .padding(32)
                    .font(.custom(fontStyle, size: 20))
                    .foregroundColor(Color(UIColor.systemRed))
            }
        }
    }
}

// Page with the logo and the form
struct PersonalLoginView: View {
    var body: some View {
        VStack {
            title()
            login()
        }
    }
}

// Preview for Xcode only
struct PersonalLoginView_Previews: PreviewProvider {
    static var previews: some View {
        PersonalLoginView()
    }
}
