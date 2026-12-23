//
//  IAPManager.swift
//  BytePal
//
//  Created by may on 7/2/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// First version of the purchases with two test products. Used by IAPView.swift, BuyView.swift and AppDelegate.swift.
import SwiftUI
import StoreKit
import Combine


// Only one object, use IAPManager.shared
class IAPManager: NSObject {
    static let shared = IAPManager()
    private override init() {
    super.init()
    }

//  Init
    // Sends a text to display and true when the purchase is finished. No view listens to it
    let purchasePublisher = PassthroughSubject<(String, Bool), Never>()
    var totalRestoredPurchases: Int = 0
    
//  Get product ID
    // Ids of the two test products
    func returnProductIDs() -> Set<String> {
        let productIDs: Set = Set([
            "io.bytepal.www.consumable",
            "BytePal_AI.BytePal_Temp.Subscription"
        ])
      return productIDs
    }
    
    
//  Get name of IAPs from AppStore
    // Asks the App Store for the products, the answer goes to productsRequest below
    func getProductsV5() {
      let productIDs = Set(returnProductIDs())
      let request = SKProductsRequest(productIdentifiers: Set(productIDs))
      request.delegate = self
      request.start()
    }
    
    
//  Get price of IAPs from App Store
    // Price with the currency of the App Store account
    func getPriceFormatted(for product: SKProduct) -> String? {
      let formatter = NumberFormatter()
      formatter.numberStyle = .currency
      formatter.locale = product.priceLocale
      return formatter.string(from: product.price)
    }
}

// Handle App Store Request
extension IAPManager: SKProductsRequestDelegate, SKRequestDelegate {
//  Request to App Store
    // Keeping the products found in productsDB
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        let badProducts = response.invalidProductIdentifiers
        let goodProducts = response.products
        if goodProducts.count > 0 {
            productsDB.shared.items = response.products
            print("bon ",productsDB.shared.items)
        }
        else {
            print("badProducts ",badProducts)
        }
    }
    
//  Display request to AppStore fail
    // The products could not be loaded
    internal func request(_ request: SKRequest, didFailWithError error: Error) {
      print("didFailWithError ",error)
      purchasePublisher.send(("Purchase request failed ",true))
    }

//  Display request to AppStore success
    // Only prints
    internal func requestDidFinish(_ request: SKRequest) {
      print("request did finish")
    }
}

// Handle Payment and States
extension IAPManager: SKPaymentTransactionObserver {
    // Called by AppDelegate.swift at launch to receive the payments
    func startObserving() {
      SKPaymentQueue.default().add(self)
    }
    
    // Called when the app closes
    func stopObserving() {
      SKPaymentQueue.default().remove(self)
    }
    
    // False when the parental control blocks the purchases
    func canMakePayments() -> Bool {
      return SKPaymentQueue.canMakePayments()
    }
    
//  Purcahse
    // Starts the payment, returns false when the user is not allowed to buy
    func purchaseV5(product: SKProduct) -> Bool {
      if !IAPManager.shared.canMakePayments() {
        return false
      } else {
        let payment = SKPayment(product: product)
      SKPaymentQueue.default().add(payment)
      }
      return true
    }
    
    
//  Handle transactions
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        transactions.forEach { (transaction) in
            switch transaction.transactionState {
                case .purchased:
                    SKPaymentQueue.default().finishTransaction(transaction)
                    purchasePublisher.send(("Purchased ",true))
                case .restored:
                    totalRestoredPurchases += 1
                    SKPaymentQueue.default().finishTransaction(transaction)
                    purchasePublisher.send(("Restored ",true))
                case .failed:
                    if let error = transaction.error as? SKError {
                        purchasePublisher.send(("Payment Error \(error.code) ",false))
                        print("Payment Failed \(error.code)")
                        print("Error Code: \(error.errorCode)")
                        print("NS Error: \(error._nsError)")
                    }
                    SKPaymentQueue.default().finishTransaction(transaction)
                case .deferred:
                    print("Ask Mom ...")
                    purchasePublisher.send(("Payment Diferred ",false))
                case .purchasing:
                    print("working on it...")
                    purchasePublisher.send(("Payment in Process ",false))
                default:
                    break
            }
        }
    }
    
//  Restore prucahse
    // Asks Apple for the purchases already made
    func restorePurchasesV5() {
      totalRestoredPurchases = 0
      SKPaymentQueue.default().restoreCompletedTransactions()
    }
    
//  Display transaction completion
    // All the old purchases were received
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
      if totalRestoredPurchases != 0 {
          purchasePublisher.send(("IAP: Purchases successfull restored!",true))
      } else {
          purchasePublisher.send(("IAP: No purchases to restore!",true))
      }
    }
    
//  Handle payment error
    // The restore failed or was cancelled
    func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Error) {
      if let error = error as? SKError {
          if error.code != .paymentCancelled {
              purchasePublisher.send(("IAP Restore Error: " + error.localizedDescription,false))
          } else {
              purchasePublisher.send(("IAP Error: " + error.localizedDescription,false))
          }
      }
    }
}
