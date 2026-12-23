//
//  PlayWav.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
// Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Plays the voice of BytePal. Used by MessageHistory.swift.
import AVFoundation

// Standalone Class to Play .wav files after they are received from the BytePal Server when interacting with the agent
class Sounds {
    
    // Kept outside of the function, otherwise the player is freed before the sound is finished
    static var audioPlayer:AVAudioPlayer?
    
    // Playing the file at the path soundfile. An error is only printed
    static func playSounds(soundfile: String) {
        print("Got here1")
        //if let path = Bundle.main.path(forResource: soundfile, ofType: nil){
        print("Got here2")
        
        do{
            print("Got here")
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
