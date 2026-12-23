//
//  MessageInformation.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/25/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Content of one message, given to MessageView.swift to draw it.
import Foundation


//  Message Meta Data
// isCurrentUser is true for the user and false for BytePal
struct MessageInformation {
    var content: String
    var isCurrentUser: Bool
}


