//
//  Constants.swift
//  SwiftUIChatMessage
//
//  Created by Scott Hom on 6/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation
import Network

var API_HOSTNAME: String = "https://api.bytepal.io"
var WEBPAGE_HOSTNAME: String = "https://www.bytepal.io"
//var API_HOSTNAME: String = "http://34.73.221.176:8001/"
// Test server on the local network in plain http. Only used by Components/Messages, which is not in the app
var TEST_SERVER_API_HOSTNAME: String = "http://192.168.86.24:8080/"
// Old height of the navigation bar, not used
let navigationBarHeight: Int = 168

// Answer of the login endpoints, not used because each function declares its own struct
struct IDResponse: Codable {
    var user_id: String
}

// Old format of /interact, not used because the answer is now an audio file
struct InteractResponse: Codable {
    var user_id: String
    var text: String
    var type: String
}

// NSURLError

// Error code when the phone cannot reach the server, not used
let cannotConnectToServer: Int = -1004

//class NetworkStatus: ObservableObject {
//    // Personal
//    @Published var status: Bool?
//    @Published var connectedToCellular: Bool?
//    static var isConnected: Bool?
//    static var isExpensive: Bool?
//    static let monitor = NWPathMonitor()
//    
//    // Model
//    static public let shared = NetworkStatus()
//    private var monitor: NWPathMonitor
//    private var queue = DispatchQueue.global()
//    var isOn: Bool = true
//    var connType: ConnectionType = .wifi
//    val listener: () -> Void
//
//    private init() {
//        self.monitor = NWPathMonitor()
//        self.queue = DispatchQueue.global(qos: .background)
//        self.monitor.start(queue: queue)
//    }
//}
