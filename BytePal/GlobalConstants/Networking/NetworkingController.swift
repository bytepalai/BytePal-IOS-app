//
//  NetworkingController.swift
//  BytePal
//
//  Created by may on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation
// Checks if the phone has a network. Used by the login pages to choose between the server and the saved messages.
import Network
import SwiftUI

//extension NetStatus {
//    static func startNetworkMonitoring() {
//        let monitor = NWPathMonitor()
//        let queue = DispatchQueue(label: "Monitor")
//        monitor.start(queue: queue)
//    }
//
//    static func getNetworkConnectionStatus() -> Bool {
//        return self.monitor.currentPath.status == .satisfied
//    }
//
//    static func getCellularConnectionStatus() -> Bool {
//        return self.monitor.currentPath.isExpensive
//    }
//
//    static func createJSON(data: [String: String]) -> String {
//        let jsonData = try! JSONSerialization.data(withJSONObject: data)
//        let jsonNSString = NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue)
//        let jsonString = jsonNSString! as String
//        return jsonString
//    }
//}

import Network

// Types of network, not used yet
public enum ConnectionType {
    case wifi
    case ethernet
    case cellular
    case unknown
}

// Reads the network state of IOS, it does not contact the BytePal server
class NetworkStatus {
    
    // Prints the network state. The monitor is not started, so the values are the ones by default
    static func getNetworkStatus() {
        let monitor = NWPathMonitor()
        print("-------- status: \(monitor.currentPath.status)")
        print("-------- isConstrained: \(monitor.currentPath.isConstrained)")
        print("-------- availableInterfaces: \(monitor.currentPath.availableInterfaces)")
    }
    
    // Calls completion with {"status": true or false, "cellular": true or false} on a background thread.
    // The monitor is never cancelled, so completion can be called again each time the network changes
    static func checkNetworkStatus(completion: @escaping ([String : Bool]) -> Void) {
        let monitor = NWPathMonitor()
        var connectionStatus = [String: Bool]()
        
        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
                print("----- Connected")
                connectionStatus["status"] = true
            } else {
                print("----- NOT Connected")
                connectionStatus["status"] = false
            }

            connectionStatus["cellular"] = path.isExpensive ? true : false
            print("------ cellular: \(connectionStatus["cellular"]! ? true: false)")
            completion(connectionStatus)
        }
        
        let queue = DispatchQueue(label: "Monitor")
        monitor.start(queue: queue)
    }

}

