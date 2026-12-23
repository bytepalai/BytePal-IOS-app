//
//  MessagesController.swift
//  BytePal
//
//  Created by may on 8/27/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation

extension Messages {
    
    // Gives the number of messages left as a text, or an error to display
    func getMessagesLeft(userID: String, completion: @escaping (String) -> Void) {
        Networking().post("messages_left", data: ["user_id": userID]) { text in
            struct responseStruct: Decodable {
                var messages_left: String
            }
            let answer = text?.data(using: .utf8).flatMap { try? JSONDecoder().decode(responseStruct.self, from: $0) }
            completion(answer?.messages_left.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Error: Unable to get number of messages left")
        }
    }
}
