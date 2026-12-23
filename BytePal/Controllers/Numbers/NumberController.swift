//
//  File.swift
//  BytePal
//
//  Created by Scott Hom on 8/24/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Writes a number with commas. HomeView.swift creates it but does not call it.
import Foundation

// Add commas to number
// Number formatting
class NumberController {
    // 9000 gives "9,000", the separator depends on the language of the phone
    func commaSeperatedNumber(num: Int) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        return numberFormatter.string(from: NSNumber(value: num)) ?? ""
    }
}
