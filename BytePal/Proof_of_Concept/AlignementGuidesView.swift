//
//  AlignementGuides.swift
//  BytePal
//
//  Created by may on 7/20/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test of the SwiftUI alignment guides, not used.
import SwiftUI

// Four words in a column, two of them moved
struct AlignementGuidesView: View {
    var body: some View {
        VStack(alignment: .leading) {
            Text("Banana")
            // Its right side is aligned with the left side of the others
            Text("Banana")
                .alignmentGuide(.leading){d in d[.trailing]}
            // The column uses the leading guide, so this trailing one changes nothing
            Text("Apple")
                .alignmentGuide(.trailing){d in d[.leading]}
            Text("Banana")
//            Text("Canteloup")
        }
            .border(Color.black, width: 2)
    }
}

// Preview for Xcode only
struct AlignementGuides_Previews: PreviewProvider {
    static var previews: some View {
        AlignementGuidesView()
    }
}
