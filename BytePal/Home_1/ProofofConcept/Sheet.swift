//
//  Sheet.swift
//  BytePal
//
//  Created by Scott Hom on 11/9/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test of a page opened as a sheet, not used by the app.
import SwiftUI
import SafariServices

// The button opens the terms in WebView.swift
struct SheetView: View {
    @State var isShowingDetail: Bool = false
    var body: some View {
        Button(action: {
            self.isShowingDetail.toggle()
        }, label: {
            Text("Show detail")
        })
            .sheet(
                isPresented: self.$isShowingDetail,
                content: {
                    WebView(url: URL(string: termsAndConditions)!)
                }
            )
    }
}

struct Sheet_Previews: PreviewProvider {
    static var previews: some View {
        SheetView()
    }
}
