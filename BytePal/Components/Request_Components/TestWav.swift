//
//  TestWav.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Test button to play a wav file. Not linked to any screen.
import SwiftUI

// Swift UI View to Play the Wav Files
struct TestWav: View {
    var body: some View {
    Button(action: {
        // Only a file name and not a full path, so the player does not find the file
        Sounds.playSounds(soundfile: "flowtron_v2.wav")

    }) {Text("Sing")
        }
}
}

// Preview for Xcode only
struct TestWav_Previews: PreviewProvider {
    static var previews: some View {
        TestWav()
    }
}
