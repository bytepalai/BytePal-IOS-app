//
//  ContentView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

import SwiftUI
import Foundation

struct ContentView: View {
    @EnvironmentObject var userInformation: UserInformation
    
    var body: some View {
         //BytepalWav()
         //TestWav()
        
        // The chat replaces the login page. When it was opened on top of it, each new message closed it after a signup
        if userInformation.isShowingChatView {
            NavigationView {
                if userInformation.isShowingHomeView {
                    HomeView()
                } else {
                    ChatView()
                }
            }
        } else {
            LoginView()
        }
        
//        IAPView(productsStore: ProductsStore.shared)
        
        //ShareView()
        
        //IAPCard(image:"message3", category:"Unlimited Messages",heading:"$14.99/month", author:"select" )
        // NavigationBar()
        
    }
}
