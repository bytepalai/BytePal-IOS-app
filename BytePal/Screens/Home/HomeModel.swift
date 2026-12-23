//
//  HomeModel.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// Sizes and card types of the old home screen. Nothing uses them in the current HomeView.
import Foundation

let titleLogoSize: Int = 60
let titleTextSize: Int = 28
    
// Last messages, not used. The Messages object in MessagesModel.swift has them
var lastMessages: [String: String] = [
    "lastUserMessage": "",
    "lastChatbotMessage": ""
]

// Card Type and order in which cards appear from top to bottom
let homeViewCardType: [String] = [
    "typing",
    "female user",
    "BytePal",
    "BytePal",
    "BytePal"
    ]

// Card button types
