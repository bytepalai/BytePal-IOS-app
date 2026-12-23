//
//  AlignementGuides.swift
//  BytePal
//
//  Created by Scott Hom on 7/20/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Questions
////  - What are the underscores?

// Test of the SwiftUI alignment guides, not used.
import SwiftUI

// Four words in a column, two of them moved
struct AlignementGuidesView: View {
    var body: some View {
        GeometryReader { geometry in
            VStack(alignment: .trailing) {
                LabelView(text: "Apple", color: Color(UIColor.systemRed))
                    .alignmentGuide(.trailing, computeValue: { _ in 50})
                LabelView(text: "Banana", color: Color(UIColor.systemYellow))
                    .alignmentGuide(.trailing, computeValue: { _ in -50})
                LabelView(text: "Canteloup", color: Color(UIColor.systemGreen))
                    .alignmentGuide(.trailing, computeValue: { _ in 50})
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
    }
}

// Coloured label used by the test above
struct LabelView: View {
    var text: String
    var color: Color
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(color)
                .frame(width: 192, height: 32)
                .cornerRadius(10)
            Text(text)
                .foregroundColor(Color(UIColor.white))
                .padding(16)
        }
    }
}

// Preview for Xcode only
struct AlignementGuides_Previews: PreviewProvider {
    static var previews: some View {
        AlignementGuidesView()
    }
}
