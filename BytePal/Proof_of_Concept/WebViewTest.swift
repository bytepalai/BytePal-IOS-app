//
//  WebView.swift
//  BytePal
//
//  Created by Scott Hom on 7/17/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Shows a web page inside the app. Page is used by AccountSettingsView.swift for the terms and the privacy policy.
import SwiftUI
import WebKit

// Wraps the WKWebView of UIKit so SwiftUI can display it. request is the page to load
struct Page : UIViewRepresentable {
    
    let request: URLRequest
    
    // Creating the web view one time
    func makeUIView(context: Context) -> WKWebView  {
        return WKWebView()
    }
    
    // Loads the page again each time SwiftUI updates the view
    func updateUIView(_ uiView: WKWebView, context: Context) {
        uiView.load(request)
    }
    
}

// Test page with the BytePal website
struct WebViewTest: View {
    var body: some View {
        Page(request: URLRequest(url: URL(string: "https://bytepal.io/")!))
    }
}

// Preview for Xcode only
struct WebViewTest_Previews: PreviewProvider {
    static var previews: some View {
        WebViewTest()
    }
}
