//
//  ProductDB.swift
//  BytePal
//
//  Created by may on 7/12/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Products for BuyView.swift, part of the first version of the purchases that is not used.
import Foundation
import StoreKit

// Only one object, use productsDB.shared
final class productsDB: ObservableObject, Identifiable {
  static let shared = productsDB()
  var items:[SKProduct] = []
  {
    willSet {
      DispatchQueue.main.async {
        self.objectWillChange.send()
      }
    }
  }
}
