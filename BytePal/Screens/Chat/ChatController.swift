//
//  ChatController.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Reads a text out loud with the IOS voice. Nothing calls it now, the voice comes from the server (PlayWav.swift).
import Foundation
import AVKit

// Text to speech helper
class Chat {
    //  TTS
    // Speaking the message with the British female Siri voice
    func speak(message: String) -> () {
        let utterance = AVSpeechUtterance(string: message)
        utterance.voice = AVSpeechSynthesisVoice(identifier: "com.apple.ttsbundle.siri_female_en-GB_compact")
        // Speed of the voice, between 0 and 1 where 0.5 is the normal speed
        utterance.rate = 0.4

        // The synthesizer only lives in this function, so the voice can stop before the end
        let synthesizer = AVSpeechSynthesizer()
        synthesizer.speak(utterance)
    }
}
