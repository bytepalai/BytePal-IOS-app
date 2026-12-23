//
//  MessagesModel.swift
//  BytePal
//
//  Created by may on 8/27/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Old place of the Messages class, the one in use is in MessageHistory.swift. Not in the Xcode target.
import Foundation

// Use this for mainting message history between views
// list has one dictionary per message with id, content and isCurrentUser
class Messages: ObservableObject {
    @Published var list: [[String: Any]] = [[String: Any]]()
    @Published var messagesLeft: Int = -1
    @Published var lastMessages: [String] = [String]()
}
