//
//  NavigationLinkPopToRoot.swift
//  BytePal
//
//  Created by may on 10/31/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test to come back to the first page from a page opened by another one. Not used by the app.
import SwiftUI

// First page. Putting isActive back to false closes all the pages above
struct NavigationLinkPopToRoot: View {
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

struct NavigationLinkPopToRoot_Previews: PreviewProvider {
    static var previews: some View {
        NavigationLinkPopToRoot()
    }
}
