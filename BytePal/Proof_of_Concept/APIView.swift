//
//  API.swift
//  BytePal
//
//  Created by may on 7/12/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation

func loginApp() {
    let semaphore = DispatchSemaphore (value: 0)

    // Test account given by the environment of the Xcode scheme, never written in the code
    let email: String = ProcessInfo.processInfo.environment["BYTEPAL_TEST_EMAIL"] ?? ""
    let password: String = ProcessInfo.processInfo.environment["BYTEPAL_TEST_PASSWORD"] ?? ""
    let parameters = Networking().createJSON(data: ["email": email, "password": password])
    
    let dataPOST = parameters.data(using: .utf8)
    var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/login")!,timeoutInterval: requestTimeout)
    request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpMethod = "POST"
    request.httpBody = dataPOST

    let task = URLSession.shared.dataTask(with: request) { data, response, error in
      guard let data = data else {
        print(String(describing: error))
        // Without this signal the wait below never ends and the app freezes
        semaphore.signal()
        return
      }
      print(String(data: data, encoding: .utf8)!)
      semaphore.signal()
    }

    task.resume()
    semaphore.wait()
}

func createAgent() {
    let semaphore = DispatchSemaphore (value: 0)

    let userID: String = ProcessInfo.processInfo.environment["BYTEPAL_TEST_USER_ID"] ?? ""
    let parameters = Networking().createJSON(data: ["user_id": userID])
    
    let dataPOST = parameters.data(using: .utf8)
    var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/create_agent")!,timeoutInterval: requestTimeout)
    request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpMethod = "POST"
    request.httpBody = dataPOST

    let task = URLSession.shared.dataTask(with: request) { data, response, error in
      guard let data = data else {
        print(String(describing: error))
        // Without this signal the wait below never ends and the app freezes
        semaphore.signal()
        return
      }
      print(String(data: data, encoding: .utf8)!)
      semaphore.signal()
    }

    task.resume()
    semaphore.wait()
}
