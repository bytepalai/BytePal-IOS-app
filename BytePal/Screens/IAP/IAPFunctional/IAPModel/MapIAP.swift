//
//  MapIAP.swift
//  BytePal
//
//  Created by Paul Ngouchet on 9/1/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//


import Foundation

//  Product information for IAP
// Texts of each subscription card, found with the price in dollars. Used by IAPCard.swift.
// A price that is not listed here crashes the card, so change this when the price changes in the App Store
let MAPIAP = ["$5.99":["message1", "5000 Messages","$5.99/month", "select"],
               "$7.99":["message2", "10000 Messages", "$7.99/month", "select"],
               "$9.99":["message3", "Unlimited Messages", "$9.99/month", "select"]]
