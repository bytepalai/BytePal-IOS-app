//
//  ShareView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 9/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Share button that opens the IOS share page. No screen uses it for now.
import SwiftUI

// Share icon
struct ShareView: View {
    
    // Changed on each tap but never read
    @State private var isShareSheetShowing = false
    
    var body: some View {
        Button(action:shareButton){
            Image(systemName: "square.and.arrow.up")
                .font(.largeTitle)
        }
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

// Preview for Xcode only
struct ShareView_Previews: PreviewProvider {
    static var previews: some View {
        ShareView()
    }
}
