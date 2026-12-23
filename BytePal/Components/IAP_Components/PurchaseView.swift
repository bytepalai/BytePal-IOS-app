//
//  ContentView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Page with the three subscriptions to buy, the restore button and the terms.
// No screen of this branch opens it, so nobody can buy a subscription for now.
import Foundation
import SwiftUI
import StoreKit
import Combine

// Purchase page
struct PurchaseView : View {
    
    // True during a purchase, the page is disabled so the user cannot tap two times
    @State private var isDisabled : Bool = false
    
    // Needed to close this page
    @Environment(\.presentationMode) var presentationMode
    
    // Closing the page
    private func dismiss() {
        self.presentationMode.wrappedValue.dismiss()
    }

    var body: some View {
                           
        ScrollView (showsIndicators: false) {
            VStack {
                Text("Get Premium Membership").font(.title)
                    .fontWeight(.black)
                    .foregroundColor(.primary)
                    .lineLimit(3)
                Text("Choose one of the packages below")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                self.purchaseButtons()
                //self.aboutText()
                
                ZStack{
                    RoundedRectangle(cornerRadius: 25, style: .continuous)
                    .fill(convertHextoRGB(hexColor: "ffffff"))
                    .padding(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 0))
                    .shadow(color: convertHextoRGB(hexColor: "000000").opacity(0.33), radius: 4, x: 3, y: 3)
                    VStack {
                        self.helperButtons()
                        self.termsText().frame(width: UIScreen.main.bounds.size.width)
                        self.dismissButton()
                        
                    }
                    .background(convertHextoRGB(hexColor:"f8f4f4"))
                    
                }
                
            }
            .background(convertHextoRGB(hexColor:"ebf6f5"))
            .frame(width : UIScreen.main.bounds.size.width)
        }.disabled(self.isDisabled)
    }

    // MARK:- View creations
    
    // One button per App Store product, disabled when the subscription is already active
    func purchaseButtons() -> some View {
        // remake to ScrollView if has more than 2 products because they won't fit on screen.
        VStack {
            ForEach(ProductsStore.shared.products, id: \.self) { prod in
               
                VStack{
                // Runs when the user taps on the card
                PurchaseButton(block: {
                    self.purchaseProduct(skproduct:prod)
                    //Spacer()
                }, product: prod).disabled(IAPManager.shared.isActive(product:prod))
                    Spacer()
                    Spacer()
                }
                
                // Old version with one button written for each product
                /*PurchaseButton(block: {
                    self.purchaseProduct(skproduct:ProductsStore.shared.products[0])
                    //Spacer()
                }, product: ProductsStore.shared.products[0]).disabled(IAPManager.shared.isActive(product: ProductsStore.shared.products[0]))
            
            Spacer()
            Spacer()
            
             PurchaseButton(block: {
                              self.purchaseProduct(skproduct:ProductsStore.shared.products[1])
                              //Spacer()
                          }, product: ProductsStore.shared.products[1]).disabled(IAPManager.shared.isActive(product: ProductsStore.shared.products[1]))
            Spacer()
            Spacer()
              PurchaseButton(block: {
                              self.purchaseProduct(skproduct:ProductsStore.shared.products[2])
                              //Spacer()
                          }, product: ProductsStore.shared.products[2]).disabled(IAPManager.shared.isActive(product: ProductsStore.shared.products[2]))*/
            }
            //Spacer()
            //Spacer()
        }
    }
    
    // Terms, restore and privacy buttons
    func helperButtons() -> some View{
        HStack {
            Button(action: { 
                self.termsTapped()
            }) {
                Text("Terms of use").font(.footnote)
            }
            Button(action: { 
                self.restorePurchases()
            }) {
                Text("Restore purchases").font(.footnote)
            }
            Button(action: { 
                self.privacyTapped()
            }) {
                Text("Privacy policy").font(.footnote)
            }
            }.padding()
    }
    
    // Text of another product, not displayed
    func aboutText() -> some View {
        Text("""
                • Unlimited searches
                • 100GB downloads
                • Multiplatform service
                """).font(.subheadline).lineLimit(nil)
    }
    
    // The subscription terms Apple asks to show, text is in Constants.swift
    func termsText() -> some View{
        // Set height to 600 because SwiftUI has bug that multiline text is getting cut even if linelimit is nil.
        VStack {
            Text(terms_text).font(.footnote).lineLimit(nil).padding()
            Spacer()
            }.frame(height: 350)                                        
    }
    
    // Button to leave without buying
    func dismissButton() -> some View {
        Button(action: { 
            self.dismiss()
        }) {
            Text("Not now").font(.footnote)
            }.padding()
    }
    
    //MARK:- Actions
    
    // Restoring the purchases, closes the page when it worked. An error is not shown to the user
    func restorePurchases(){
        
        IAPManager.shared.restorePurchases(success: { 
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()
            self.dismiss()
            
        }) { (error) in
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()
            
        }
    }
    
    // Not done yet, the button does nothing
    func termsTapped(){
        
    }
    
    // Not done yet, the button does nothing
    func privacyTapped(){
        
    }
    
    // Buying skproduct. The page is disabled until IAPManager calls success or failure
    func purchaseProduct(skproduct : SKProduct){
        print("did tap purchase product: \(skproduct.productIdentifier)")
        isDisabled = true
        IAPManager.shared.purchaseProduct(product: skproduct, success: { 
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()
            self.dismiss()
        }) { (error) in
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()
        }        
    }
}
