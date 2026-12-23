//
//  Settings.swift
//  BytePal
//
//  Created by may on 7/8/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Settings screen: email of the user, terms, privacy policy and logout. Opened from the navigation bar.
import SwiftUI
import CoreData

// Settings page
struct AccountSettingsView: View {
    var socialMediaAuth: SocialMediaAuth = SocialMediaAuth()
    // container is never set and never used
    var container: NSPersistentContainer!
    @FetchRequest(entity: User.entity(), sortDescriptors: []) var UserInformationCoreDataRead: FetchedResults<User>
    @Environment(\.managedObjectContext) var moc
    @EnvironmentObject var userInformation: UserInformation
    @EnvironmentObject var messages: Messages
    @EnvironmentObject var googleDelegate: GoogleDelegate
    // The name is misleading, true sends the user to LoginView and not to the chat
    @State var isShowingChatView: Bool = false
    // email and name are not used, the email displayed comes from userInformation
    var email: String = ""
    @State var name: String = ""
    
    // Logging out of Facebook or Google, deleting the User rows and going back to the login.
    // The saved messages and userInformation are not cleared, so the next user sees this chat
    func logout() {
        // Clear User ID on Logout
        socialMediaAuth.logout()
        for userInformation in UserInformationCoreDataRead {
            moc.delete(userInformation)
        }
        try? self.moc.save()

        // Go to Login View
        self.isShowingChatView = true
    }
    
    // Temp
    // Example text, the real name of the user is not displayed
    @State var fullName: String = "ExampleUsername963"
    
    var body: some View {
        VStack {
            
            // Top part with the picture and the username
            VStack(alignment:.leading) {
                Text("Account")
                    .foregroundColor(.appFontColorBlack)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                HStack {
                    Image("profileImage")
                        .resizable()
                        .frame(width: 100, height: 100, alignment: .center)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(Color.appTranspatentWhite, lineWidth: 5, antialiased: true)  )
                        .shadow(radius: 50)
                    BytePalTextFieldView(title: "Username", textFieldPlaceHolder: "", text: self.$fullName)
                        .disabled(true)

                }
            }
            .padding()
            .padding(.bottom, 100)
            .background(LinearGradient(gradient: Gradient(colors: [Color.appGreen, Color.appLightGreen]), startPoint: .bottomLeading, endPoint: .topLeading)
                            .blur(radius: 100.0)
                            .edgesIgnoringSafeArea(.all))
            
            // List with the email, the links and the logout button, moved up over the green part
            GeometryReader { proxy in
                List {
                    //TODO: use data arry instead of hardcoded strings and destinations
                    NavigationLink(
                        // Opens an empty page with the word "Destination"
                        destination: Text("Destination"),
                        label: {
                            TitleWithSubTitleCell(title: "Email", subTitle: self.userInformation.email)
                        })
//                        TextLink(title: "About", url: "Terms and Conditions")
                    TextLink(title: "Terms and Conditions", url: "Terms and Conditions")
                    TextLink(title: "Privacy Policy", url: "Privacy Policy")
                    
                    
                    Button(action: {
                        logout()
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
            
            NavigationLink(destination: LoginView().environment(\.managedObjectContext, moc).environmentObject(userInformation).environmentObject(messages).environmentObject(googleDelegate), isActive: $isShowingChatView ){EmptyView()}
        }
        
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
    var title: String
    var url: String
    
    var body: some View {
        NavigationLink(
            destination: self.getWebPage(name: url),
            label: {
                Text(title)
            }
        )
            .padding([.top, .bottom], 20)
    }
}

// Finds the address of the page
extension TextLink {
    // name is the title of the page. An unknown name gives the URL "Error" which is not a web page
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
}

// Preview for Xcode only
struct AccountSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AccountSettingsView()
                .previewDevice("iPhone 11")
        }
    }
}

