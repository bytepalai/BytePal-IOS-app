//
//  WebView.swift
//  BytePal
//
//  Created by Scott Hom on 11/9/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Shows a web page inside the app, used for the terms and the privacy policy in AccountSettingsView.swift.
import SwiftUI
import SafariServices


// Wrap WebView UIKit View
struct WebView: UIViewControllerRepresentable {
    
    // Arguments
    let url: URL
    
    // Creates the Safari page, called once by SwiftUI
    func makeUIViewController(context: UIViewControllerRepresentableContext<WebView>) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }

    // Nothing to change, the url stays the same as long as the page is open
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: UIViewControllerRepresentableContext<WebView>) {
    }

}
struct WebView_Previews: PreviewProvider {
    static var previews: some View {
        WebView(url: URL(string: "https://www.apple.com/")!)
    }
}
