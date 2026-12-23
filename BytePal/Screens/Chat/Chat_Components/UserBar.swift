//
//  UserBar.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Bar at the top of the chat with the BytePal logo. Used by ChatView.swift.
import SwiftUI

//  User Inforamtion Bar (Top)
// Only shows the logo, there is no information about the user in it
struct UserBar: View{
    var body: some View {
        GeometryReader { geometry in
            VStack(){
                Image("logo")
                    .resizable()
                    .frame(width: 48, height: 48)
                    .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.16), radius: 2, x: 2, y: 3)
                .padding(EdgeInsets(top: 0, leading: 0, bottom: 32, trailing: 0))
            }
            .frame(width: geometry.size.width, height: 48)
        }
    }
}

// Preview for Xcode only
struct UserBar_Previews: PreviewProvider {
    static var previews: some View {
        UserBar()
    }
}
