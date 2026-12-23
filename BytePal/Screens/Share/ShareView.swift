//
//  ShareView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 9/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import SwiftUI

struct ShareView: View {
    
    @State private var isShareSheetShowing = false
    
    var body: some View {
        Button(action:shareButton){
            Image(systemName: "square.and.arrow.up")
                .font(.largeTitle)
        }
    }
    
    func shareButton(){
        isShareSheetShowing.toggle()
        
        let url = URL(string: Webpage_HOSTNAME)
        let av = UIActivityViewController(activityItems: [url!], applicationActivities: nil)
        
        // An iPad needs to know where to show the page, without it the app crashes
        let rootView = UIApplication.shared.windows.first?.rootViewController?.view
        av.popoverPresentationController?.sourceView = rootView
        av.popoverPresentationController?.sourceRect = CGRect(x: rootView?.bounds.midX ?? 0, y: rootView?.bounds.midY ?? 0, width: 0, height: 0)
        
        UIApplication.shared.windows.first?.rootViewController?.present(av, animated:true, completion:nil)
        
    }
}

struct ShareView_Previews: PreviewProvider {
    static var previews: some View {
        ShareView()
    }
}
