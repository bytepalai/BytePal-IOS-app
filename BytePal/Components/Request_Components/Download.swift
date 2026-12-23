//
//  Download.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Downloads the voice of BytePal from /interact with Alamofire. Called by BytepalRequest.swift.
import Foundation
import Alamofire
import AVFoundation

// Groups the download call
class Download {
    
    // Posting parameters as JSON on url and saving the wav file in the answer.
    // completion receives the text of BytePal (read in the "message" header) and the path of the wav file
    static func downloadWav(url: String, parameters:Parameters,
                            completion: @escaping (String, String) -> Void) {
        
        // Kept as is, although the server answers with a wav file
        let headers: HTTPHeaders = [
            "Accept": "application/json"
        ]
        
        // Always the same file voice.wav in Documents, so each answer replaces the previous one
        let destination: DownloadRequest.Destination = { _, _ in
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let fileURL = documentsURL.appendingPathComponent("voice.wav")
            return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
            
        }
        
        print("start")
        // Sending the message and downloading the voice
        AF.download(
            url,
            method: .post,
            parameters: parameters,
            encoding: JSONEncoding.default,
            headers: headers,
            to: destination)
            .downloadProgress(closure: { (progress) in
                //progress closure
                
            })
            // Alamofire calls this on the main thread
            .responseData { response in
                
                print(response)
                // Nothing happens on an error, completion is not called and the user does not know that the message failed
                if response.error == nil, let voicePath = response.fileURL?.path {
                    print("stop")
                    print(voicePath)
                    // The text of BytePal is in the "message" header because the body is the audio
                    if let message = response.response?.allHeaderFields["message"] as? String {
                        print(message)
                        completion(message, voicePath)
                        print(message, voicePath)
                    }
                    
                }
        }
        
    }
    
}
