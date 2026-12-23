//
//  NavigationProgramatic.swift
//  BytePal
//
//  Created by may on 7/20/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test to open a page from code instead of a tap on a link, not used.
import SwiftUI

// The button changes the flag and the invisible link opens the chat
struct NavigationProgramatic: View {
    @State private var isShowingDetailView = false
    
    var body: some View {
        NavigationView {
                VStack {
                    NavigationLink(destination: ChatView(), isActive: $isShowingDetailView) { EmptyView() }
                    Button("Tap to show detail") {
                        self.isShowingDetailView = true
                    }
                }
                .navigationBarTitle("Navigation")
            }
    }
}

// Preview for Xcode only
struct NavigationProgramatic_Previews: PreviewProvider {
    static var previews: some View {
        NavigationProgramatic()
    }
}
