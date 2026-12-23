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

// Calls to the chatbot
class MakeRequest {
    // Posting the message on /interact. completion receives the text of BytePal and the path of the voice file.
    // It is only called when the server answered
    static func sendMessage(message: String,
                            userID: String,
                            completion: @escaping (String, String) -> Void) {

        print("----------- userID (SEND): \(userID)")
        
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
        // Body of /interact. type is "user" because the message comes from the user
        let parameters: Parameters = [
            "user_id": userID,
            "text":message,
            "type":"user"
        ]
        
        // The answer of /interact is the voice file, with the text in a header
        Download.downloadWav(url: urlRequest, parameters:parameters){
            response1, response2 in
            responseFromChatBot = response1
            voicePath = response2
            completion(responseFromChatBot!, voicePath!)
        }
    }
    
    // Same call on the test server, used only while developing
    static func sendMessageTestServer(message: String,
                            userID: String,
                            completion: @escaping (String) -> Void) {

        var responseFromChatBot: String = ""
        
        //      Define header of POST Request
        let urlRequest =  "\(TEST_SERVER_API_HOSTNAME)/interact"
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/interact")!,
                                 timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
        
        // Header
        let headers: HTTPHeaders = [
            "Accept": "application/json"
        ]
        
        //Define body of POST Request
        let parameters: Parameters = [
            "user_id": userID,
            "text":message,
            "type":"user"
        ]
        
//        AF.request(urlRequest, method: .post, parameters: parameters, headers: headers).responseJSON { response in
//            
//            if let statusCode = response.response?.statusCode {
//                switch statusCode {
//                    case 503:
//                        print("----- Error: Service unavailable 503")
//                    case 200:
//                        responseFromChatBot = response
//                        completion(responseFromChatBot)
//                    default:
//                        print("----- Error: \(statusCode)")
//                }
//            }
//            
//        }
        
        
    }
}
