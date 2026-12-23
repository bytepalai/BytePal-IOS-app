//
//  ShareBoxView.swift
//  BytePal
//
//  Created by Scott Hom on 11/2/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Small share button of the old top bar, used by UserBarOnly.swift.
import SwiftUI

// width is the width of the screen in points
struct ShareBoxView: View {
    var width: CGFloat
    @State private var isShareSheetShowing = false
     
    
    var body: some View {
        Button(
            action: shareButton,
            label: {
                Image(systemName: "square.and.arrow.up")
                    .foregroundColor(Color(UIColor.systemBlue))
                    .font(.custom(fontStyle, size: 22))
                    .frame(alignment: .trailing)
                    .padding([.trailing], width*0.025)
            }
        )
    }
    
    // Opens the IOS share page. On an iPad it needs an anchor, without it the app crashes
    func shareButton(){
        isShareSheetShowing.toggle()
        
        let url = URL(string: WEBPAGE_HOSTNAME)
        let av = UIActivityViewController(activityItems: [url!], applicationActivities: nil)
        
        UIApplication.shared.windows.first?.rootViewController?.present(av, animated:true, completion:nil)
        
    }
}

//struct ShareBoxView_Previews: PreviewProvider {
//    static var previews: some View {
//        ShareView()
//            .environment(\.colorScheme, .dark)
//
//        ShareView()
//            .environment(\.colorScheme, .light)
//    }
//}
