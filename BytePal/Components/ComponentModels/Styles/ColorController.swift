//
//  ColorController.swift
//  BytePal
//
//  Created by Scott Hom on 8/7/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Converts a hex color to a SwiftUI color. Used by almost all the views.
import Foundation
import SwiftUI

// Convert a string with hex value to it's correspnding Color Object
// hexColor is 6 characters without the #, for example "109cb4". Crashes when it is not hexadecimal
func convertHextoRGB(hexColor: String) -> Color {
    let color: Int = Int(hexColor, radix: 16)!
    // Keeps only the last 8 bits, one color channel
    let mask = 0x0000FF
    let r = Int(color >> 16) & mask
    let g = Int(color >> 8) & mask
    let b = Int(color) & mask

    // SwiftUI wants values between 0 and 1
    let red = Double(r) / 255.0
    let green = Double(g) / 255.0
    let blue = Double(b) / 255.0
    
    return Color(red: red, green: green, blue: blue)
}
