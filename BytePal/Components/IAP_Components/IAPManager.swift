//
//  IAPManager.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//


import UIKit
import StoreKit

// Error given to the purchase page when this phone is not allowed to buy or a purchase is already running
enum IAPError : LocalizedError {
    case notAllowed
    case alreadyPurchasing
    case receiptNotVerified(status: Int)
}

public typealias SuccessBlock = () -> Void
public typealias FailureBlock = (Error?) -> Void
public typealias ProductsBlock = ([SKProduct]) -> Void

let IAP_PRODUCTS_DID_LOAD_NOTIFICATION = Notification.Name("IAP_PRODUCTS_DID_LOAD_NOTIFICATION")

class IAPManager : NSObject{
    
    private var sharedSecret = ""
    @objc static let shared = IAPManager()
    @objc private(set) var products = [SKProduct]()
    // user_id of the logged in user, the purchase is saved on it. Set after each login, nil after the logout
    var userID: String? {
        didSet {
            // A payment can arrive before the login. It stays in the queue of Apple and it is handled now
            if userID != nil && userID != oldValue {
                paymentQueue(SKPaymentQueue.default(), updatedTransactions: SKPaymentQueue.default().transactions)
            }
        }
    }
    // True when the receipt was already asked again to the App Store, to do it only once
    private var didRefreshReceipt = false
    
    private override init(){}
    private var productIds : Set<String> = []
    
    private var didLoadsProducts : ProductsBlock?
    
    private var successBlock : SuccessBlock?
    private var failureBlock : FailureBlock?
    
    private var refreshSubscriptionSuccessBlock : SuccessBlock?
    private var refreshSubscriptionFailureBlock : FailureBlock?
    
    // MARK:- Main methods
    
    @objc func startWith(arrayOfIds : Set<String>!, sharedSecret : String, callback : @escaping  ProductsBlock){
        SKPaymentQueue.default().add(self)
        self.didLoadsProducts = callback
        self.sharedSecret = sharedSecret
        self.productIds = arrayOfIds // The error is happening right here
        loadProducts()
    }
    
    // Called when the app closes
    func stopObserving() {
        SKPaymentQueue.default().remove(self)
    }
    
    func expirationDateFor(_ identifier : String) -> Date?{
        return UserDefaults.standard.object(forKey: identifier) as? Date
    }
    
    func isActive(product : SKProduct) -> Bool {
        if let date = expirationDateFor(product.productIdentifier), Date() < date {
            return true
        } else {
            return false
        }
    }
    
    func purchaseProduct(product : SKProduct, success: @escaping SuccessBlock, failure: @escaping FailureBlock){
        
        // failure must be called, otherwise the purchase page stays disabled
        guard SKPaymentQueue.canMakePayments() else {
            failure(IAPError.notAllowed)
            return
        }
        guard SKPaymentQueue.default().transactions.last?.transactionState != .purchasing else {
            failure(IAPError.alreadyPurchasing)
            return
        }        
        self.successBlock = success
        self.failureBlock = failure
        let payment = SKPayment(product: product)
        SKPaymentQueue.default().add(payment)
    }
    
    func restorePurchases(success: @escaping SuccessBlock, failure: @escaping FailureBlock){
        self.successBlock = success
        self.failureBlock = failure
        SKPaymentQueue.default().restoreCompletedTransactions()
    }
    
    /* It's the most simple way to send verify receipt request. Consider this code as for learning purposes. You shouldn't use current code in production apps.
     This code doesn't handle errors.
     */
    func refreshSubscriptionsStatus(callback : @escaping SuccessBlock, failure : @escaping FailureBlock){
        
        self.refreshSubscriptionSuccessBlock = callback
        self.refreshSubscriptionFailureBlock = failure
        
        // An empty receipt was sent to Apple when the file was missing
        guard let receiptUrl = Bundle.main.appStoreReceiptURL, let receiptData = try? Data(contentsOf: receiptUrl).base64EncodedString() else {
            if didRefreshReceipt {
                didRefreshReceipt = false
                self.refreshSubscriptionFailureBlock?(nil)
                self.cleanUpRefeshReceiptBlocks()
                return
            }
            didRefreshReceipt = true
            refreshReceipt()
            // do not call block in this case. It will be called inside after receipt refreshing finishes.
            return
        }
        didRefreshReceipt = false
        
        // Apple asks to try the production server first. It answers 21007 for a sandbox receipt (TestFlight, App Review and Debug)
        verifyReceipt(receiptData: receiptData, receiptUrl: receiptUrl, urlString: "https://buy.itunes.apple.com/verifyReceipt")
    }
    
    // Sending the receipt to Apple. Calls itself one time with the sandbox server when Apple asks for it
    private func verifyReceipt(receiptData: String, receiptUrl: URL, urlString: String){
        let requestData = ["receipt-data" : receiptData, "password" : self.sharedSecret, "exclude-old-transactions" : true] as [String : Any]
        var request = URLRequest(url: URL(string: urlString)!)
        request.httpMethod = "POST"
        request.setValue("Application/json", forHTTPHeaderField: "Content-Type")
        let httpBody = try? JSONSerialization.data(withJSONObject: requestData, options: [])
        request.httpBody = httpBody
        
        URLSession.shared.dataTask(with: request)  { (data, response, error) in
            DispatchQueue.main.async {
                if let data = data {
                    if let json = (try? JSONSerialization.jsonObject(with: data, options: .allowFragments)) as? Dictionary<String, Any> {
                        // 0 is a valid receipt, any other number means that Apple refused it
                        let status = json["status"] as? Int ?? -1
                        if status == 21007 && !urlString.contains("sandbox") {
                            self.verifyReceipt(receiptData: receiptData, receiptUrl: receiptUrl, urlString: "https://sandbox.itunes.apple.com/verifyReceipt")
                            return
                        }
                        if status == 0 {
                            self.parseReceipt(json, url:receiptUrl)
                            return
                        }
                        self.refreshSubscriptionFailureBlock?(IAPError.receiptNotVerified(status: status))
                        self.cleanUpRefeshReceiptBlocks()
                        return
                    }
                } else {
                    print("error validating receipt: \(error?.localizedDescription ?? "")")
                }
                self.refreshSubscriptionFailureBlock?(error)
                self.cleanUpRefeshReceiptBlocks()                
            }
            }.resume()        
    }
    
    /* It's the most simple way to get latest expiration date. Consider this code as for learning purposes. You shouldn't use current code in production apps.
     This code doesn't handle errors or some situations like cancellation date.
     */
    private func parseReceipt(_ json : Dictionary<String, Any>, url:URL ) {
        guard let receipts_array = json["latest_receipt_info"] as? [Dictionary<String, Any>] else {
            self.refreshSubscriptionFailureBlock?(nil)
            self.cleanUpRefeshReceiptBlocks()
            return
        }
        let latestReceipt = json["latest_receipt"] as? String ?? ""
        // One dictionary per subscription, auto_renew_status is "1" when the user did not cancel it
        let renewals = json["pending_renewal_info"] as? [Dictionary<String, Any>] ?? []
        
        for receipt in receipts_array {
            // A field can be missing, skipping this receipt instead of crashing
            guard let productID = receipt["product_id"] as? String,
                let originalTransactionId = receipt["original_transaction_id"] as? String,
                let purchaseDateMs = receipt["purchase_date_ms"] as? String,
                let expiresDateMs = receipt["expires_date_ms"] as? String,
                let expiresMs = Double(expiresDateMs) else {
                print("error: receipt without the subscription fields")
                continue
            }
            let webOrderLineItemId = receipt["web_order_line_item_id"] as? String ?? ""
            let receiptUrl = "\(url)" // URL Type to String to be saved in the database
            // Apple gives milliseconds, Date wants seconds
            let date = Date(timeIntervalSince1970: expiresMs/1000)
            let willAutoRenew = renewals.contains { $0["original_transaction_id"] as? String == originalTransactionId && $0["auto_renew_status"] as? String == "1" }
            
            // Post the receipt data to the backend
            if let userID = self.userID {
                Receipt.sendReceipt(userID: userID,
                                    productID: productID,
                                    receiptUrl: receiptUrl,
                                    originalTransactionId: originalTransactionId,
                                    purchaseDateMs: purchaseDateMs,
                                    expiresDateMs: expiresDateMs,
                                    latestReceipt:latestReceipt,
                                    webOrderLineItemId: webOrderLineItemId,
                                    isSubscribed: isSubscriptionActive(receipt, now: Date()),
                                    willAutoRenew: willAutoRenew)
            }
            
            if date > Date() || UserDefaults.standard.object(forKey: productID) == nil{
                // do not save expired date to user defaults to avoid overwriting with expired date
                UserDefaults.standard.set(date, forKey: productID)
            }
        }
        self.refreshSubscriptionSuccessBlock?()
        self.cleanUpRefeshReceiptBlocks()
    }
    
    // True when the subscription is not expired and Apple did not refund it
    func isSubscriptionActive(_ receipt : Dictionary<String, Any>, now: Date) -> Bool {
        guard let expiresDateMs = receipt["expires_date_ms"] as? String, let expiresMs = Double(expiresDateMs) else {
            return false
        }
        return receipt["cancellation_date_ms"] == nil && Date(timeIntervalSince1970: expiresMs/1000) > now
    }
    
    /*
     Private method. Should not be called directly. Call refreshSubscriptionsStatus instead. 
     */
    private func refreshReceipt(){
        let request = SKReceiptRefreshRequest(receiptProperties: nil)
        request.delegate = self
        request.start()
    }
    
    private func loadProducts(){
        let request = SKProductsRequest.init(productIdentifiers: productIds)
        request.delegate = self
        request.start()
    }
    
    private func cleanUpRefeshReceiptBlocks(){
        self.refreshSubscriptionSuccessBlock = nil
        self.refreshSubscriptionFailureBlock = nil
    }
}

// MARK:- SKReceipt Refresh Request Delegate

extension IAPManager : SKRequestDelegate {
    
    func requestDidFinish(_ request: SKRequest) {
        if request is SKReceiptRefreshRequest {
            // Same callbacks as the first try, they also finish the payment
            refreshSubscriptionsStatus(callback: self.refreshSubscriptionSuccessBlock ?? {}, failure: self.refreshSubscriptionFailureBlock ?? {_ in})
        }
    }
    
    func request(_ request: SKRequest, didFailWithError error: Error){
        if request is SKReceiptRefreshRequest {
            self.didRefreshReceipt = false
            self.refreshSubscriptionFailureBlock?(error)
            self.cleanUpRefeshReceiptBlocks()            
        }
        print("error: \(error.localizedDescription)")
    }
}

// MARK:- SKProducts Request Delegate

extension IAPManager: SKProductsRequestDelegate {
    
    public func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {                
        products = response.products
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: IAP_PRODUCTS_DID_LOAD_NOTIFICATION, object: nil)
            if response.products.count > 0 {
                self.didLoadsProducts?(self.products)
                self.didLoadsProducts = nil
            }
            
        }
    }
}

// MARK:- SKPayment Transaction Observer

extension IAPManager: SKPaymentTransactionObserver {
    
    public func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        
        // Paid transactions of this call, their receipt is checked one time for all of them
        var paidTransactions = [SKPaymentTransaction]()
        for transaction in transactions {
            switch (transaction.transactionState) {
            case .purchased:
                paidTransactions.append(transaction)
                break
            case .failed:
                SKPaymentQueue.default().finishTransaction(transaction)
                print("purchase error : \(transaction.error?.localizedDescription ?? "")")
                self.failureBlock?(transaction.error)
                cleanUp()
                break
            case .restored:
                paidTransactions.append(transaction)
                break
            case .deferred, .purchasing:
                break
            default:
                break
            }
        }
        // Without a user the payment stays in the queue until the login, see userID
        if !paidTransactions.isEmpty && self.userID != nil {
            notifyIsPurchased(transactions: paidTransactions)
        }
    }
    
    private func notifyIsPurchased(transactions: [SKPaymentTransaction]) {
        refreshSubscriptionsStatus(callback: { 
            // Finished only after the check. When the check fails Apple gives the payment again at the next launch
            for transaction in transactions {
                SKPaymentQueue.default().finishTransaction(transaction)
            }
            self.successBlock?()
            self.cleanUp()
        }) { (error) in            
            // couldn't verify receipt
            self.failureBlock?(error)
            self.cleanUp()
        }
    }
    
    func cleanUp(){
        self.successBlock = nil
        self.failureBlock = nil
    }
}
