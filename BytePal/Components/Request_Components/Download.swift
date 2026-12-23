//
//  Download.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

import Foundation
import Alamofire
import AVFoundation

class Download {
    
    static func downloadWav(url: String, parameters:Parameters,
                            failure: @escaping () -> Void,
                            completion: @escaping (String, String) -> Void) {
        
        let headers: HTTPHeaders = [
            "Accept": "application/json"
        ]
        
        let destination: DownloadRequest.Destination = { _, _ in
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let fileURL = documentsURL.appendingPathComponent("voice.wav")
            return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
            
        }
        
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
            .responseData { response in
                
                // The newer branches read the text in the header "text", so both names are accepted
                let headerFields = response.response?.allHeaderFields
                if response.error == nil, response.response?.statusCode == 200, let voicePath = response.fileURL?.path,
                    let message = (headerFields?["message"] ?? headerFields?["text"]) as? String {
                    completion(message, voicePath)
                } else {
                    // Telling the chat that there is no answer, before nothing happened
                    print("Error: no answer from /interact. \(String(describing: response.error?.localizedDescription))")
                    failure()
                }
        }
        
    }
    
}
