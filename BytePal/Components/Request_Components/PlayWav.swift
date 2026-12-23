//
//  PlayWav.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
// Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Plays the voice of BytePal. Used by MessageBarView.swift.
import AVFoundation

// Standalone Class to Play .wav files after they are received from the BytePal Server when interacting with the agent
class Sounds {
    
    // Kept outside of the function, otherwise the player is freed before the sound is finished
    static var audioPlayer:AVAudioPlayer?
    
    // soundfile is the path of the wav file saved by MakeRequest
    static func playSounds(soundfile: String) {
        
        //if let path = Bundle.main.path(forResource: soundfile, ofType: nil){
        
        do{
            print(soundfile)
            audioPlayer = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: soundfile))
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            
        }
        catch {
            print("Error")
        }
        
    }
   
}
