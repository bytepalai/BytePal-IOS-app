//
//  Constants.swift
//  SwiftUIChatMessage
//
//  Created by may on 6/28/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import Foundation

var API_HOSTNAME: String = "https://api.bytepal.io"
var Webpage_HOSTNAME: String = "https://www.bytepal.io"
let navigationBarHeight: Int = 168
// Seconds before a call to the server gives up. It was infinite, so the app stayed blocked on a bad network
let requestTimeout: TimeInterval = 15
// Displayed when the server did not answer
let noAnswerMessage: String = "Unable to reach BytePal. Please check your network and try again"

struct IDResponse: Codable {
    var user_id: String
}

struct InteractResponse: Codable {
    var user_id: String
    var text: String
    var type: String
}

// NSURLError

let cannotConnectToServer: Int = -1004
