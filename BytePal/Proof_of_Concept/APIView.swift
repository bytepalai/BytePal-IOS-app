//
//  API.swift
//  BytePal
//
//  Created by Scott Hom on 7/12/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Test calls to /login and /create_agent. Nothing calls them but the file is compiled in the app.
// It contains the email and password of a test account and a user_id, they should be changed on the server.
import Foundation

// Login of the test account, prints the answer
func loginApp() {
    let semaphore = DispatchSemaphore (value: 0)

    let parameters = """
    {
        \"email\" : \"scott@gmail.com\",
        \"password\" : "password123",
    }
    """
    
    let dataPOST = parameters.data(using: .utf8)
    var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/login")!,timeoutInterval: Double.infinity)
    request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpMethod = "POST"
    request.httpBody = dataPOST

    // Without a network signal() is not called and the wait never ends
    let task = URLSession.shared.dataTask(with: request) { data, response, error in
      guard let data = data else {
        print(String(describing: error))
        return
      }
      print(String(data: data, encoding: .utf8)!)
      semaphore.signal()
    }

    task.resume()
    semaphore.wait()
}

// Creating the agent of the test user_id, prints the answer
func createAgent() {
    let semaphore = DispatchSemaphore (value: 0)

    let parameters = """
    {
        \"user_id\" : \"$2b$12$nIYu6jFKoYBF7KXbku9k5.f/LvbhMW7TpXANOEsKGPUXWhHEQOUWu\"
    }
    """
    
    let dataPOST = parameters.data(using: .utf8)
    var request = URLRequest(url: URL(string: "\(API_HOSTNAME)/create_agent")!,timeoutInterval: Double.infinity)
    request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpMethod = "POST"
    request.httpBody = dataPOST

    // Same problem without a network
    let task = URLSession.shared.dataTask(with: request) { data, response, error in
      guard let data = data else {
        print(String(describing: error))
        return
      }
      print(String(data: data, encoding: .utf8)!)
      semaphore.signal()
    }

    task.resume()
    semaphore.wait()
}
