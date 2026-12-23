//
//  Extensions.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Text of the price and of the state of a subscription. Used by PurchaseButton.swift.
import Foundation
import StoreKit



// Added to the products of the App Store
extension SKProduct {
    
    // Active, expired or not purchased, from the expiration date saved on this phone
    func subscriptionStatus() -> String {
        if let expDate = IAPManager.shared.expirationDateFor(productIdentifier) {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .medium
            
            let dateString = formatter.string(from: expDate)
            
            if Date() > expDate {
                print("Subscription expired: \(localizedTitle) at: \(dateString)")
                return "Subscription expired: \(localizedTitle) at: \(dateString)"
            } else {
                print("Subscription active: \(localizedTitle) until:\(dateString)")
                return "Subscription active: \(localizedTitle) until:\(dateString)"
            }
        } else {
            print("Subscription not purchased: \(localizedTitle)")
            return "Subscription not purchased: \(localizedTitle)"
        }
    }
    
    // Price with the currency of the App Store account. IAPCard.swift only knows the dollar prices
    // Crashes for a product that is not a subscription
    func localizedPrice() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = priceLocale
        let text = formatter.string(from: price)
        let period = subscriptionPeriod!.unit
        var periodString = ""
        switch period {
        case .day:
            periodString = "day"
        case .month: 
            periodString = "month"
        case .week:
            periodString = "week"
        case .year:
            periodString = "year"
        default:
            break
        }
        let unitCount = subscriptionPeriod!.numberOfUnits
        let unitString = unitCount == 1 ? periodString : "\(unitCount) \(periodString)s"
        return text!
        //return (text ?? "") + "\nper \(unitString)"
    }
}
