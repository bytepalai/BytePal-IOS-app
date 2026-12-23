//
//  Avatar.swift
//  BytePal
//
//  Created by Scott Hom on 6/30/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test page to choose the voice, the volume, the speed and the pitch of the IOS text to speech. Not used.
import SwiftUI
import Speech

// Slider between 0 and 1 for one setting of the voice
struct voiceSlider: View {
    var type: String
    @State public var value: Double = 0.1

    var body: some View {
        VStack {
            Text("\(type)").font(.custom(fontStyle, size: 20))
            Slider(value: $value, in: 0...1, step: 0.1)
            Text("The \(type) is \(value)")
        }
    }
}

// Menu to choose the voice, shows the id of the chosen one
struct voicePicker: View {
    var voiceName = ["Arthur", "Daniel", "Martha", "Aaron", "Fred", "Nicky", "Samantha", "Tessa", "Alex"]
    // Name displayed and id of the voice in IOS
    var voiceMap = [
        "Arthur" : "com.apple.ttsbundle.siri_male_en-GB_compact",
        "Daniel" : "com.apple.ttsbundle.Daniel-compact",
        "Martha" : "com.apple.ttsbundle.siri_female_en-GB_compact",
        "Aaron" : "com.apple.ttsbundle.siri_male_en-US_compact",
        "Fred" : "com.apple.speech.synthesis.voice.Fred",
        "Nicky" : "com.apple.ttsbundle.siri_female_en-US_compact",
        "Samantha" : "com.apple.ttsbundle.Samantha-compact",
        "Tessa" : "com.apple.ttsbundle.Tessa-compact",
        "Alex" : "com.apple.speech.voice.Alex"
        
    ]
   @State public var selectedVoice = 0

   var body: some View {
      VStack {
         Picker(selection: $selectedVoice, label: Text("Voice").font(.custom(fontStyle, size: 20))) {
            ForEach(0 ..< voiceName.count) {
               Text(self.voiceName[$0])
            }
         }
        Text("The voice is \(voiceName[selectedVoice]) and their ID is \(voiceMap[voiceName[selectedVoice]]!)")
      }
   }
}

// Page with the picture of the chatbot, the menu, the sliders and the button to speak
struct Avatar: View {
    // IOS accepts a volume from 0 to 1, a rate from 0 to 1 and a pitch from 0.5 to 2
    @State public var volume: Float = 1.0
    @State public var rate: Float = 0.4
    @State public var pitchMuliplier: Float = 1.0
    @State public var selectedVoice = 0
    var voiceName = ["Arthur", "Daniel", "Martha", "Aaron", "Fred", "Nicky", "Samantha", "Tessa", "Alex"]
     var voiceMap = [
         "Arthur" : "com.apple.ttsbundle.siri_male_en-GB_compact",
         "Daniel" : "com.apple.ttsbundle.Daniel-compact",
         "Martha" : "com.apple.ttsbundle.siri_female_en-GB_compact",
         "Aaron" : "com.apple.ttsbundle.siri_male_en-US_compact",
         "Fred" : "com.apple.speech.synthesis.voice.Fred",
         "Nicky" : "com.apple.ttsbundle.siri_female_en-US_compact",
         "Samantha" : "com.apple.ttsbundle.Samantha-compact",
         "Tessa" : "com.apple.ttsbundle.Tessa-compact",
         "Alex" : "com.apple.speech.voice.Alex"
         
     ]
    
    // Speaking a fixed sentence with the chosen settings
    func speak() -> () {
        let utterance = AVSpeechUtterance(string: "Good afternoon, how are you.")
//        utterance.voice = AVSpeechSynthesisVoice(identifier: "com.apple.ttsbundle.siri_female_en-GB_compact")
        utterance.voice = AVSpeechSynthesisVoice(identifier: "\(self.voiceMap[self.voiceName[self.selectedVoice]]!)")
        utterance.volume = self.volume
        utterance.rate = self.rate
        utterance.pitchMultiplier = self.pitchMuliplier
        
        // The synthesizer only lives in this function, so the voice can stop before the end
        let synthesizer = AVSpeechSynthesizer()
        synthesizer.speak(utterance)
    }

    var body: some View {
        
        GeometryReader{ geometry in
            VStack {
                ZStack{
                    Circle()
                    .size(CGSize(width: 132, height: 132))
                    .foregroundColor(Color(UIColor.white))
                    .shadow(radius: 7)
                    // 375 is the width in points of the phone used for the design, 132 the size of the circle
                    .padding(EdgeInsets(top: 0, leading: (375/2)-(132/2), bottom: 0, trailing: 0))
                    Image("chatbot")
                        .resizable()
                        .frame(width: 128, height: 128)
                    
                }
                .frame(width: 375, height: 128)
                Picker(selection: self.$selectedVoice, label: Text("Voice: \(self.voiceName[self.selectedVoice])").font(.custom(fontStyle, size: 20))) {
                    ForEach(0 ..< self.voiceName.count) {
                        Text(self.self.voiceName[$0])
                   }
                }
                Text("Volume: \(self.volume)").font(.custom(fontStyle, size: 20))
                // Goes up to 10 although IOS stops at 1
                Slider(value: self.$volume, in: 0...10, step: 0.1)
                Text("Rate: \(self.rate)").font(.custom(fontStyle, size: 20))
                Slider(value: self.$rate, in: 0...1, step: 0.1)
                Text("Pitch: \(self.pitchMuliplier)").font(.custom(fontStyle, size: 20))
                Slider(value: self.$pitchMuliplier, in: 0...2, step: 0.1)
                // Button to speak
                Button(action: {
                    self.speak()
                }){
                    Image(systemName: "mic")
                        .font(.system(size: 34))
                        .foregroundColor(convertHextoRGB(hexColor: "ffffff"))
                        .background(
                            Circle()
                                .fill(convertHextoRGB(hexColor: "186ad2"))
                                .frame(width: 64, height: 64)
                        )
                        .padding(EdgeInsets(top: 48, leading: 0, bottom: 0, trailing: (375/2)+128))
                    .shadow(radius: 2)
                        
                }
                    .padding(EdgeInsets(top: 0, leading: 375 - 48, bottom: 0, trailing: 0))
                Spacer()
            }
        }
    }
}

// Preview for Xcode only
struct Avatar_Previews: PreviewProvider {
    static var previews: some View {
        Avatar()
    }
}
