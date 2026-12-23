//
//  ContentView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// First view of the app, created by SceneDelegate.swift. It only shows LoginView.
import SwiftUI
import Foundation

// The commented views below were used to test one screen at a time
struct ContentView: View {
    // LoginView goes to the chat by itself when the user is already logged in
    var body: some View {
         //BytepalWav()
         //TestWav()
        
        LoginView()
        
        //IAPView(productsStore: ProductsStore.shared)
        
        //ShareView()
        
        //IAPCard(image:"message3", category:"Unlimited Messages",heading:"$14.99/month", author:"select" )
        // NavigationBar()
        
    }
}
