//
//  NetworkingController.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation

class Networking {
    
    enum endpoinType {
        case login
        case register
        case interact
    }
    
    // Answer of a POST request, given on the main thread. text is nil when nothing usable came back
    typealias Answer = (_ text: String?) -> Void
    
    // Sends the fields as JSON to one path of the server, without blocking the screen
    func post(_ path: String, data: [String: String], completion: @escaping Answer) {
        var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/\(path)")!, timeoutInterval: requestTimeout)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = self.createJSON(data: data).data(using: .utf8)
        URLSession.shared.dataTask(with: request) { data, response, error in
            let text: String? = data.flatMap { String(data: $0, encoding: .utf8) }
            DispatchQueue.main.async { completion(text) }
        }.resume()
    }
    
    // Reads user_id in the answer of a login, or "" when it is not there
    static func userID(in text: String?) -> String {
        struct responseStruct: Decodable {
            var user_id: String
        }
        guard let data = text?.data(using: .utf8) else { return "" }
        return (try? JSONDecoder().decode(responseStruct.self, from: data))?.user_id ?? ""
    }
    
    func createJSON(data: [String: String]) -> String {
        let jsonData = try! JSONSerialization.data(withJSONObject: data)
        let jsonNSString = NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue)
        let jsonString = jsonNSString! as String
        return jsonString
    }
}
