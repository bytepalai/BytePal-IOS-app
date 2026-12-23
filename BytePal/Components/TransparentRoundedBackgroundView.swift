//
//  TransparentRoundedBackgroundView.swift
//  BytePal
//
//  Created by Scott Hom on 11/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Background of the text fields of the signup page. Used by SignupView.swift.
import SwiftUI

// Transparent white rectangle, cornerRadius is in points
struct TransparentRoundedBackgroundView: View {
    var cornerRadius: CGFloat
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .foregroundColor(.appTranspatentWhite)
    }
}
