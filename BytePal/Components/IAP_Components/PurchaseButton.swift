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
    
    var block : SuccessBlock!
    var product : SKProduct!

    // Not used, the texts come from MAPIAP
    @State private var image = ""
    @State private var plan = ""
    @State private var price = ""
    @State private var action = ""
       
    
    var body: some View {
        
        Button(action: { 
            // Starting the purchase
            self.block()
            print("price is", self.product.localizedPrice())
            print(self.product.localizedPrice())
            //Spacer()
           
        }) {
            IAPCard(price:String(self.product.localizedPrice()))
            //Spacer()
            
            //Text(product.localizedPrice()).lineLimit(nil).multilineTextAlignment(.center).font(.subheadline)
            }
    }
        
}
