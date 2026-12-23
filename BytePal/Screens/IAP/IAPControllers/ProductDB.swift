//
//  ProductDB.swift
//  BytePal
//
//  Created by may on 7/12/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Products of the App Store in RAM for IAPView.swift and BuyView.swift.
import Foundation
import StoreKit

// Update list of products
// Only one object, use productsDB.shared
final class productsDB: ObservableObject, Identifiable {
  static let shared = productsDB()
  var items:[SKProduct] = []
  {
    // Telling the views to redraw when the products arrive
    willSet {
      DispatchQueue.main.async {
        self.objectWillChange.send()
      }
    }
  }
}
