//
//  BytepalRequest.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

import Foundation
import AVFoundation
import Alamofire

class MakeRequest {
    static func sendMessage(message: String,
                            userID: String,
                            failure: @escaping () -> Void,
                            completion: @escaping (String, String) -> Void) {
        
        var responseFromChatBot: String?
        var voicePath : String?
        //      Define header of POST Request
        let urlRequest =  "\(API_HOSTNAME)/interact"
        
        //Define body of POST Request
        
        let parameters: Parameters = [
            "user_id": userID,
            "text":message,
            "type":"user"
        ]
        
        Download.downloadWav(url: urlRequest, parameters:parameters, failure: failure){
            response1, response2 in
            responseFromChatBot = response1
            voicePath = response2
            completion(responseFromChatBot!, voicePath!)
            //semaphore.signal()
        }
    }
}
