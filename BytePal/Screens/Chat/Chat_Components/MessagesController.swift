//
//  MessagesController.swift
//  BytePal
//
//  Created by Scott Hom on 8/27/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Gets the old messages (/history) and the number of messages left from the server. Added to the Messages class of MessagesModel.swift.
import Foundation

// Both functions wait for the answer, so they block the thread that calls them
extension Messages {
    
    
    // Make request to /history endpoint
    func getHistory(userID: String) -> [[String: String]] {
            
            // Dictionary to store messages
            var messagHistoryData: [[String: String]]?
        
            let semaphore = DispatchSemaphore (value: 0)

    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/history")!,timeoutInterval: Double.infinity)
            request.httpMethod = "POST"
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            
        
    //      Define body of POST Request
            let parameters = """
            {
            \"user_id\": \"\(userID)\"
            }
            """
            let dataPOST = parameters.data(using: .utf8)
            request.httpBody = dataPOST

    //      Create POST Request
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
    //          Handle response
                // No network: signal() is missing so the wait below never ends and the app freezes
                guard let data = data else {
                    print(String(describing: error))
                    return
                }
                do {
                    let responseJSON = try? JSONSerialization.jsonObject(with: data, options: [])
                    if let responseJSON = responseJSON as? [String: [[String: String]]] {
                        // The answer is {user_id: [{"text": "..."}]}
                        messagHistoryData = responseJSON[userID]
                    }
                    
                    // Ouput HTTP Status Code if status code not success
                    if let httpResponse = response as? HTTPURLResponse {
                        if httpResponse.statusCode != 200 {
                            print("Error BP: HTTP Status code \(httpResponse.statusCode). \(DebugBP.debug())")
                        }
                    }
                    
                } catch {
                    print(error)
                }
                semaphore.signal()
            }
            task.resume()
            semaphore.wait()
            // Return loginStatus
        
        // The key is Error and not text, so the chat displays its own error message for this row
        return messagHistoryData ?? [["Error" : "Message history was unssucessfuly retrieved"]]
    }

    
    // Asks /messages_left for this user_id and returns the number as text.
    // Called by UpgradeButton in HomeView.swift when the home screen appears
    func getMessagesLeft(userID: String) -> String {
            var messagesLeftResponse: String?
            // Used to wait for the answer, so the calling thread is blocked
            let semaphore = DispatchSemaphore (value: 0)

    //      Define header of POST Request
            var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/messages_left")!,timeoutInterval: Double.infinity)
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpMethod = "POST"
        
    //      Define body of POST Request
            let parameters = """
            {
            \"user_id\": \"\(userID)\"
            }
            """
            let dataPOST = parameters.data(using: .utf8)
            request.httpBody = dataPOST
            
    //      Define JSON response format
            // The server sends the number as a string, not as an int
            struct responseStruct: Decodable {
                var messages_left: String
            }

    //      Create POST Request
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
    //          Handle response
                guard let data = data else {
                    print(String(describing: error))
                    return
                }
                do {
                    
                    let reponseObject = try JSONDecoder().decode(responseStruct.self, from: data)
                    let responseData: String = reponseObject.messages_left
                    
                    // remove white spaces on response
                    messagesLeftResponse = responseData.trimmingCharacters(in: .whitespacesAndNewlines)
                    
                } catch {
                    print(error)
                }
                semaphore.signal()
            }
            task.resume()
            semaphore.wait()
        
            // Return loginStatus
            return messagesLeftResponse ?? "Error: Unable to get number of messages left"
        
    }
}
