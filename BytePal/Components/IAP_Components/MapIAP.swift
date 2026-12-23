//
//  MapIAP.swift
//  BytePal
//
//  Created by Paul Ngouchet on 9/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//


// Texts of each subscription card, used by IAPCard.swift.
import Foundation

// Key is the price in dollars, value is [image name, number of messages, price per month, button text].
// The price is the key, so the keys must be the exact App Store prices in dollars
let MAPIAP = ["$9.99":["message1", "5000 Messages","$9.99/month", "select"],
               "$11.99":["message2", "10000 Messages", "$11.99/month", "select"],
               "$14.99":["message3", "Unlimited Messages", "$14.99/month", "select"]]

