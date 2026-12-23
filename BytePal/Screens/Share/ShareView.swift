//
//  ShareView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 9/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Picture and share button that open the IOS share page. Used by ShareViewAccountSettings.swift.
import SwiftUI

// height is the size of the picture in points
struct ShareView: View {
    var height: CGFloat
    @Binding var rootViewIsActive: Bool
    @State private var isShareSheetShowing = false
     
    
    var body: some View {
        HStack{
            Image("female user")
                .resizable()
                .frame(width: 100, height: 100, alignment: .center)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color.appTranspatentWhite, lineWidth: 5, antialiased: true)  )
                .shadow(radius: 50)
            
            Button(action:shareButton){
                Text("Share")
                    .font(.custom(fontStyle, size: 36))
                    .foregroundColor(Color(UIColor.black))
            }
            
            Spacer()
        }
            .frame(height: self.height)
    }
    
    // Opening the share page with a link
    func shareButton(){
        isShareSheetShowing.toggle()
        
        // Link of Apple used as an example, not the one of BytePal
        let url = URL(string:"https://apple.com")
        let av = UIActivityViewController(activityItems: [url!], applicationActivities: nil)
        
        // On an iPad the share page needs an anchor, without it the app crashes here
        UIApplication.shared.windows.first?.rootViewController?.present(av, animated:true, completion:nil)
        
    }
}

//struct ShareView_Previews: PreviewProvider {
//    static var previews: some View {
//        ShareView()
//            .environment(\.colorScheme, .dark)
//        
//        ShareView()
//            .environment(\.colorScheme, .light)
//    }
//}
