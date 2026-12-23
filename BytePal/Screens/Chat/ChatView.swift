//
//  ChatView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

import Foundation
import SwiftUI
import Speech
import Combine
import CoreData

struct ChatView: View {
    var body: some View {
        GeometryReader{ geometry  in
            VStack{
                UserBar()
                    .frame(height: 64)
                VStack {
                    MessageHistory()
                        // Only the bottom of the phone. The keyboard still pushes the chat up
                        .ignoresSafeArea(.container, edges: .bottom)
                }
                // The height follows the phone, with a fixed one the text field went under the keyboard
                .frame(width: geometry.size.width)
            }
                
        }
            .navigationBarBackButtonHidden(true)
    }
}

#if DEBUG
struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView()
    }
}
#endif
