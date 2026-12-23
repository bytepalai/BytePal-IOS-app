//
//  Settings.swift
//  BytePal
//
//  Created by Scott Hom on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Settings screen: email of the user, terms, privacy policy and logout. Opened from the navigation bar.
import SwiftUI
import CoreData

// The email comes from userInformation
struct AccountSettingsView: View {
    let width: CGFloat?
    let height: CGFloat?
    @Binding var isHiddenLoginView: Bool
    @Binding var isHiddenHomeView: Bool
    @Binding var isHiddenChatView: Bool
    @Binding var isHiddenAccountSettingsView: Bool
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()
    var container: NSPersistentContainer!
    @FetchRequest(entity: Message.entity(), sortDescriptors: []) var MessagesCoreDataRead: FetchedResults<Message>
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var messages: Messages
    // The name is misleading, true sends the user to LoginView and not to the chat
    @State var isShowingChatView: Bool = false
    // email and name are not used, the email displayed comes from userInformation
    var email: String = ""
    @State var name: String = ""

    // Temp
    // Example text, the real name of the user is not displayed
    @State var fullName: String = "ExampleUsername963"
    
    
    var body: some View {
        
        VStack {
            
            // Share button
            ShareViewAccountSettings(width: (width ?? 100))
                
            // List with the email, the links and the logout button, moved up over the green part
            GeometryReader { proxy in
                List {
                    TitleWithSubTitleCell(title: "Email", subTitle: self.userInformation.email)
                    TextLink(name: "Terms and Conditions")
                    TextLink(name: "Privacy Policy")

                    Button(action: {
                        self.logout()
                    }, label: {
                        Text("Logout")
                            .foregroundColor(.darkRed)
                            .fontWeight(.bold)
                    })
                        .buttonStyle(TransparentBackgroundButtonStyle(backgroundColor: .appLightGray))
                        .frame(height: 50, alignment: .center)
                        .cornerRadius(10)
                        .shadow(radius: 2)
                        .padding()
                }
                // 20 points less than the screen, so there is a margin of 10 on each side
                .frame(width: proxy.size.width - 20, height: proxy.size.height + proxy.size.height/10, alignment: .center)
                .cornerRadius(20, antialiased: true)
                .shadow(radius: 0.5)
                .offset(x: 10, y: -proxy.size.height/6)
            }
                .background(Color.appLightGray)
                .edgesIgnoringSafeArea(.all)
                .onAppear(perform: {
                    print("------ email(AccountSettings): \(self.userInformation.email)")
                })
            
            NavigationBar(
                width: width!,
                height: height!*0.10,
                color: Color(UIColor.systemGray3),
                isHiddenHomeView: self.$isHiddenHomeView,
                isHiddenChatView: self.$isHiddenChatView,
                isHiddenAccountSettingsView: self.$isHiddenAccountSettingsView
            )
        }
            .onAppear(perform: {
                // Set current view
                self.userInformation.currentView = "AccountSettings"
            })
                .navigationBarTitle("")
                .navigationBarHidden(true)
        
    }
    
    // Logs out, deletes the user and the messages saved on this phone, clears the RAM, then shows the login page
    func logout() {
        // Set all other account logout status
        socialMediaAuth.logout(personalLoginStatus: self.userInformation.isLoggedIn)
        
        // Clear user information on logout
        for userInformation in UserInformationCoreDataRead {
            moc.delete(userInformation)
        }
        for message in MessagesCoreDataRead {
            moc.delete(message)
        }
        DispatchQueue.main.async {
            try? self.moc.save()
        }

        // Clear Environment Object
        self.userInformation.id = ""
        self.userInformation.email = ""
        self.userInformation.firstName = ""
        self.userInformation.lastName = ""
        
        //// Messages
        self.messages.list = [[String: Any]]()
        self.messages.messagesLeft = -1
        self.messages.lastMessages = [String]()
        
        // Set personal login status to logged out
        let userInformationCoreDataWrite: User = User(context: self.moc)
        userInformationCoreDataWrite.isLoggedIn = false
        DispatchQueue.main.async {
            try? self.moc.save()
        }
        for userInfo in UserInformationCoreDataRead {
            print("------------ LOGOUT (status): \(userInfo.isLoggedIn)")
        }
        self.userInformation.isLoggedIn = false
        
        // Got Login View
        self.isHiddenHomeView = true
        self.isHiddenChatView = true
        self.isHiddenAccountSettingsView = true
        self.isHiddenLoginView = false

    }

}

//MARK: Extracted Views
// Line with a title and a value under it
struct TitleWithSubTitleCell: View {
    var title: String
    var subTitle: String
    
    var body: some View {
        VStack(alignment: .leading ,spacing: 10) {
            Text(title)
                .bold()
            Text(subTitle)
        }
        .padding([.top, .bottom], 20)
    }
}

// Line that opens a web page inside the app
struct TextLink: View {
    var name: String
    @State var isShowingDetail: Bool = false
    
    var body: some View {
        Button(action: {
            self.isShowingDetail.toggle()
        }, label: {
            Text(name)
        })
            .sheet(
                isPresented: self.$isShowingDetail,
                content: {
                    WebView(url: URL(string: self.getWebURL(name: name))!)
                }
            )
            .padding([.top, .bottom], 20)
    }
}

// Finds the address of the page
extension TextLink {
    // Old version with a WKWebView, not called. getWebURL below is the one in use
    func getWebPage(name: String) -> Page{
        var url: String = ""
        
        if name == "Terms and Conditions" {
            url = termsAndConditions
        } else if name == "Privacy Policy" {
            url = privacyPolicy
        } else {
            url = "Error"
        }
        
        return Page(request: URLRequest(url: URL(string: url)!))
    }
    
    // Address of the page for this title, an unknown title gives "Error"
    func getWebURL(name: String) -> String{
        var url: String = ""
        
        if name == "Terms and Conditions" {
            url = termsAndConditions
        } else if name == "Privacy Policy" {
            url = privacyPolicy
        } else {
            url = "Error"
        }
        
        return url
    }
}

//struct AccountSettingsView_Previews: PreviewProvider {
//    static var previews: some View {
//        Group {
//            AccountSettingsView()
//        }
//    }
//}
//
