//
//  BytepalRequest.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Sends a message of the user to the chatbot. Called by MessageHistory.swift.
import Foundation
import AVFoundation
import Alamofire

// Sends the message of the user to the BytePal server
class MakeRequest {
    
    // Posting the message on /interact. completion receives the text of BytePal and the path of the voice file.
    // It is only called when the server answered
    static func sendMessage(message: String,
                            userID: String,
                            completion: @escaping (String, String) -> Void) {
        
        var responseFromChatBot: String?
        var voicePath : String?
        //      Define header of POST Request
        let urlRequest =  "\(API_HOSTNAME)/interact"
        
        // This request is never sent, Download.downloadWav does the call
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/interact")!,
                                 timeoutInterval: Double.infinity)
        
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        //Define body of POST Request
        //let userID = "$2b$12$6r5AA4ajhiPSXJBbRVjk3eaeddkG20bNpENxaACMVljiE8yX3UqKu"
        
        // Body of /interact. type is "user" because the message comes from the user
        let parameters: Parameters = [
            "user_id": userID,
            "text":message,
            "type":"user"
        ]
        
        print(userID)
        print("stuck")
        
        // The answer of /interact is the voice file, with the text in a header
        Download.downloadWav(url: urlRequest, parameters:parameters){
            response1, response2 in
            responseFromChatBot = response1
            voicePath = response2
            print("answer", responseFromChatBot!)
            completion(responseFromChatBot!, voicePath!)
            //semaphore.signal()
        }
        
        print("not stuck")
        print("response is")
        
    }
    
}
