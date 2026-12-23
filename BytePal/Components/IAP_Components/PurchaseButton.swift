//
//  PurchaseButton.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


// Button to buy one subscription, drawn as an IAPCard. Used by PurchaseView.swift.
import Foundation
import SwiftUI
import StoreKit

// block is called when the user taps, product is the App Store product to show
struct PurchaseButton : View {
    
    // Arguments
    
    //// Closure for sotre kit success indication
    var block : SuccessBlock!
    
    var product : SKProduct!
    
    var body: some View {
        
        Button(action: {
            
            // Starting the purchase
            self.block()
            print("price is", self.product.localizedPrice())
            print(self.product.localizedPrice())
           
        }) {
            
            IAPCard(price:String(self.product.localizedPrice()))
            
            }
    }
        
}
