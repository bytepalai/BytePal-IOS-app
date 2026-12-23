//
//  MessageModel.swift
//  BytePal
//
//  Created by Scott Hom on 10/14/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Messages of the chat kept in RAM and shared by every screen, SceneDelegate.swift creates it.
import Foundation
import SwiftUI

// Shared with every view as an environment object
class Messages: ObservableObject {
    // Each message is {"id": UUID, "content": String, "isCurrentUser": Bool}, index 0 is the newest
    @Published var list: [[String: Any]] = [[String: Any]]()
    // -1 means the number was not asked yet
    @Published var messagesLeft: Int = -1
    // Texts of the last messages
    @Published var lastMessages: [String] = [String]()
}
