//
//  File.swift
//  BytePal
//
//  Created by may on 8/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Copy of Controllers/Numbers/NumberController.swift, not in the Xcode target.
import Foundation

// Number formatting
class NumberController {
    // 9000 gives "9,000", the separator depends on the language of the phone
    func commaSeperatedNumber(num: Int) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        return numberFormatter.string(from: NSNumber(value: num)) ?? ""
    }
}
