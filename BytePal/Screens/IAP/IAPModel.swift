//
//  IAPModel.swift
//  BytePal
//
//  Created by Scott Hom on 10/23/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// List of the subscriptions shown by IAPView.swift.
import SwiftUI

// Subscription attributes 
// The prices are written here, they do not come from the App Store
class IAPViewModel: ObservableObject {
    var subscriptions = [
        Subscription(
            id: UUID(uuidString: "BytePal.AI.Unlimited.Messages.Subscription") ?? UUID(),
            price: 14.99,
            messageCount: -1,
            imageName: "unlimitedMessages"
        ),
        Subscription(
            id: UUID(uuidString: "BytePal.AI.10000.Messages.Subscription") ?? UUID(),
            price: 12.99,
            messageCount: 10000,
            imageName: "10000Messages"
        ),
        Subscription(
            id: UUID(uuidString: "BytePal.AI.5000.Messages.Subscription") ?? UUID(),
            price: 10.99,
            messageCount: 5000,
            imageName: "5000Messages"
        )
    ]
    
    
    // One subscription card
    struct Subscription: Identifiable {
        var id: UUID = UUID()
        var price: Double
        var messageCount: Int
        var imageName: String
        
        // Text for the number of messages
        var messageCountLabel: String {
            messageCount == -1 ? "Unlimited Messages":"\(messageCount) Messages"
        }
        // Always in dollars, even for a user in another country
        var pricePerMonthLabel: String {
            "$ \(price) / Month "
        }
        
        // Picture from the asset catalog
        var image: Image {
            Image(imageName)
        }
    }
}
