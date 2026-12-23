//
//  ProductsStore.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


// Keeps the App Store products in RAM for the purchase screen. Started by SceneDelegate.swift at launch.
import Foundation
import SwiftUI
import Combine
import StoreKit

// Singleton, use ProductsStore.shared
class ProductsStore : ObservableObject {
    
    static let shared = ProductsStore()
    
    // Subscriptions shown by PurchaseView, empty until the App Store answers
    @Published var products: [SKProduct] = []
    @Published var anyString = "123" // little trick to force reload ContentView from PurchaseView by just changing any Published value
    
    // Changes anyString so the views reading this store are drawn again
    func handleUpdateStore(){
        anyString = UUID().uuidString
    }
    
    // Loading the three subscriptions from the App Store
    func initializeProducts(){
        IAPManager.shared.startWith(arrayOfIds: [subscription_1, subscription_2, subscription_3], sharedSecret: shared_secret) { products in
            self.products = products
            
            // Putting the last product first. It assumes that there are three products,
            // when the App Store returns one or two the app crashes at launch
            var temp = self.products[0]
            self.products[0] = self.products[2]
            var temp2 = self.products[1]
            self.products[1] = temp
            self.products[2] = temp2
        }
       
    }
}
