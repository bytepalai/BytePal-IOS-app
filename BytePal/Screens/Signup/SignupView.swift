//
//  SignupView.swift
//  BytePal AI, LLC
//
//  Created by Scott Hom on 7/17/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Signup page with email, first name, last name and password. Calls /register then /create_agent.
// Opened by the envelope button in LoginView.swift.
import SwiftUI
import CoreData

// Page with the four text fields and the Signup button
struct SignupView: View {
    
    // Arguments
    
    var width: CGFloat?
    var height: CGFloat?
    
    // Constants
    private let cornerRadious: CGFloat = 8
    private let buttonHeight: CGFloat = 60
    private let cornerRadiusTextField: CGFloat = 15.0
    private let viewHeightTextField: CGFloat = 75
    private let mainViewSpacing: CGFloat = 60
    private let textFieldSpace: CGFloat = 30
    private let backgroundBlurRadious: CGFloat = 400
    
    // Control which view is being shown
    @Binding var isHiddenLoginView: Bool
    @Binding var isHiddenChatView: Bool
    @Binding var isHiddenSignupView: Bool
    
    // BytePal Objects
    
    // Core Data
    var container: NSPersistentContainer!
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    
    // Environment Object
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var googleDelegate: GoogleDelegate
    @ObservedObject var keyboard = KeyboardResponder()
    
    // Observable Objects
    
    // States
    
    //// Text  field states
    @State var email: String = ""
    @State var givenName: String = ""
    @State var familyName: String = ""
    @State var password: String = ""
    
    //// Control which view is being shown
    @State var isShowingSignupError: Bool = false
    // Error text, it is set but this page does not display it
    @State var signupError: String = ""
    @State var isShowingChatView: Bool = false
    
    var body: some View {
        
        VStack(alignment: .leading) {
            
            // Back button
            Button (
                action: {
                    self.isHiddenLoginView = false
                    self.isHiddenSignupView = true
                },
                label: {
                    HStack {
                        Image(systemName: "chevron.left")
                            .foregroundColor(Color(UIColor.systemBlue))
                            .font(title2Custom)
                        Text("Back")
                            .foregroundColor(Color(UIColor.systemBlue))
                            .font(title2Custom)
                    }
                }
            )
                .padding()
                .isHidden(keyboard.isUp, remove: keyboard.isUp)
            
            // Main signup view
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading) {
                    
                    
                    VStack(spacing: textFieldSpace){
                        Text("I am full of thoughts to share with you")
                            .foregroundColor(.appFontColorBlack)
                            .font(.largeTitle)
                            .fontWeight(.regular)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding()
                            .isHidden(keyboard.isUp, remove: keyboard.isUp)
                        
                        ZStack {
                            TransparentRoundedBackgroundView(cornerRadius: cornerRadiusTextField)
                            VStack(alignment: .leading) {
                                Text("Email")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.appFontColorBlack)
                                TextField("Enter email", text: $email)
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                            }
                            .padding()
                        }
                        .frame(height: viewHeightTextField, alignment: .center)
                        ZStack {
                            TransparentRoundedBackgroundView(cornerRadius: cornerRadiusTextField)
                            VStack(alignment: .leading) {
                                Text("First Name")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.appFontColorBlack)
                                TextField("Enter first name", text: $givenName)
                                    .disableAutocorrection(true)
                            }
                            .padding()
                        }
                        .frame(height: viewHeightTextField, alignment: .center)
                        ZStack {
                            TransparentRoundedBackgroundView(cornerRadius: cornerRadiusTextField)
                            VStack(alignment: .leading) {
                                Text("Last Name")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.appFontColorBlack)
                                TextField("Enter last name", text: $familyName)
                                    .disableAutocorrection(true)
                            }
                            .padding()
                        }
                        .frame(height: viewHeightTextField, alignment: .center)
                        ZStack {
                            TransparentRoundedBackgroundView(cornerRadius: cornerRadiusTextField)
                            VStack(alignment: .leading) {
                                Text("Password")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.appFontColorBlack)
                                SecureField("Enter password", text: $password)
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                            }
                            .padding()
                        }
                        .frame(height: viewHeightTextField, alignment: .center)
                    }
                        .padding()
                    
                    // Signup button (seperaete from main signup part to center the button)
                    ////  button centering logic is done using the alignmenet guide modifier on the VStack
                    VStack {
                        Button(action: {
                            if self.email != "" && self.givenName != "" && self.familyName != "" && self.password != "" {
                                self.signup()
                            }
                            else {
                                self.signupError = "Error missing signup field"
                            }
                        }, label: {
                            Text("Signup")
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        })
                        .frame(width: (width ?? CGFloat(200))*0.70, height: 60, alignment: .center)
                            .background(Color.appGreen)
                            .cornerRadius(cornerRadious, antialiased: true)
                            .shadow(radius: 50)
                            .animation(.easeIn)
                    }
                        .alignmentGuide(.leading, computeValue: { _ in ( -((width ?? CGFloat(200)) - (width ?? CGFloat(200))*0.70)/2)})
                    
                }
                
            }
        }
            .background(
                
                // Make background have a green linear gradiate
                LinearGradient(
                    gradient: Gradient(
                        colors:
                            [
                                Color.appLightGreen,
                                Color.appGreen
                            ]
                    ),
                    startPoint: .topLeading,
                    endPoint: .leading
                )
                    .blur(radius: backgroundBlurRadious)
                    .edgesIgnoringSafeArea(.all)
                
            )
            .frame(width: self.width, height: self.height)
            
    }
    
    // Make a request to server /signup endpoiunt
    func signup () {
        let semaphore = DispatchSemaphore (value: 0)
        let parameters = """
        {
            \"email\": \"\(self.email)\",
            \"password\": \"\(self.password)\",
            \"first_name\": \"\(self.givenName)\",
            \"last_name\": \"\(self.familyName)\"
        }
        """
        let postData = parameters.data(using: .utf8)

        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/register")!,timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = postData
    
        // The server answers {"user_id": "..."} for a new account
        struct responseStruct: Decodable {
            var user_id: String
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            // No network: signal() is missing so the wait below never ends and the app freezes
            guard let data = data else {
                print(String(describing: error))
                return
            }
            do {
                if String(data: data, encoding: .utf8)! == "User Email already Exist" {
                    self.signupError = "User is already signed up"
                } else {
                    // Set user id
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let userID: String = reponseObject.user_id
                    
                    // Init IAP
                    IAPManager.shared.initIAP(userID: userID)

                    // Save user information to cache
                    if UserInformationCoreDataRead.count == 0 {
                        // Is not logged in
                        
                        let userInformationCoreDataWrite: User = User(context: self.moc)
                        userInformationCoreDataWrite.id = userID
                        userInformationCoreDataWrite.email = self.email
                        userInformationCoreDataWrite.givenName = self.givenName
                        userInformationCoreDataWrite.familyName = self.familyName
                        DispatchQueue.main.async {
                            try? self.moc.save()
                        }
                    } else if UserInformationCoreDataRead.count > 0 && UserInformationCoreDataRead[0].isLoggedIn == false {
                        // Is logged (After termination)
                        
                        for userInformation in UserInformationCoreDataRead {
                            moc.delete(userInformation)
                        }
                        
                        let userInformationCoreDataWrite: User = User(context: self.moc)
                        userInformationCoreDataWrite.id = userID
                        userInformationCoreDataWrite.email = self.email
                        userInformationCoreDataWrite.givenName = self.givenName
                        userInformationCoreDataWrite.familyName = self.familyName
                        
                        DispatchQueue.main.async {
                            try? self.moc.save()
                        }
                    }
                    
                    // Write user information to RAM
                    DispatchQueue.main.async {
                        self.userInformation.id = userID
                        self.userInformation.email = self.email
                        self.userInformation.givenName = self.givenName
                        self.userInformation.familyName = self.familyName
                        self.userInformation.fullName = self.givenName + " " + self.familyName
                    }

                    // Create agent
                    DispatchQueue.main.async {
                        self.createAgent(id: userID)
                    }
                    
                }
            } catch {
                print(error)
            }
            semaphore.signal()
        }
        task.resume()
        semaphore.wait()
    }
    
    // Make a request to server /create_agent endpoiunt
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

        // promise han dler (completion handler in Apple Dev Doc)
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            // No network: signal() is missing so the wait below never ends and the app freezes
            guard let data = data else {
                print(String(describing: error))
                return
            }
            do {
                // Parse response
                let dataResponse: String = String(data: data, encoding: .utf8)!
                if dataResponse != "New Agent created" {
                    err = 1
                }
            }
            semaphore.signal()
        }
        task.resume()
        semaphore.wait()

        if err == 0 {
            self.isShowingSignupError = false
            self.isHiddenLoginView = true
            self.isHiddenSignupView = true
            self.isHiddenChatView = false
        } else {
            print("------- Agent ALREADY created")
        }
    }
}
