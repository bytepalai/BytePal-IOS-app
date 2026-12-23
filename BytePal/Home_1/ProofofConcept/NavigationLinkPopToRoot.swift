//
//  NavigationLinkPopToRoot.swift
//  BytePal
//
//  Created by Scott Hom on 10/31/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test to come back to the first page from a page opened by another one. Not used by the app.
import SwiftUI

// First page. Putting isActive back to false closes all the pages above
struct NavigationLinkPopToRoot: View {
    @State var isActive : Bool = false

    var body: some View {
        NavigationView {
            NavigationLink(
                destination: ContentView2(rootIsActive: self.$isActive),
                isActive: self.$isActive
            ) {
                Text("Hello, World!")
            }
            .isDetailLink(false)
            .navigationBarTitle("Root")
        }
    }
}

// Second page, passes the binding to the third one
struct ContentView2: View {
    @Binding var rootIsActive : Bool

    var body: some View {
        NavigationLink(destination: ContentView3(shouldPopToRootView: self.$rootIsActive)) {
            Text("Hello, World #2!")
        }
        .isDetailLink(false)
        .navigationBarTitle("Two")
    }
}

// Third page, the button sets the binding to false to go back to the first page
struct ContentView3: View {
    @Binding var shouldPopToRootView : Bool

    var body: some View {
        VStack {
            Text("Hello, World #3!")
            Button (action: { self.shouldPopToRootView = false } ){
                Text("Pop to root")
            }
        }.navigationBarTitle("Three")
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
