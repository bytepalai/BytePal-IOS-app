//
//  BytepalWav.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Test button that sends "hi" to the server and plays the voice. Not linked to any screen.
import SwiftUI

// Test view
struct BytepalWav: View {
    var body: some View {
        Button(action: {
            
            // In the background so the button does not block
            DispatchQueue.global(qos: .userInitiated).async {
                // executing functions in here sends user message first
                // Uses the fixed user_id of a test account
                MakeRequest.sendMessage(message: "hi", userID:"$2b$12$6r5AA4ajhiPSXJBbRVjk3eaeddkG20bNpENxaACMVljiE8yX3UqKu"){
                    response1, response2 in
                    print("API Result")
                    print(response1)
                    Sounds.playSounds(soundfile: response2)
                }
            }
            
        }){
            Text("Messaging")
        }
    }
}

// Preview for Xcode only
struct BytepalWav_Previews: PreviewProvider {
    static var previews: some View {
        BytepalWav()
    }
}
